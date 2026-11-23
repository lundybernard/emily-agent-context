//! An adapter: properties over stored inputs, and methods that act on them.

use std::cell::OnceCell;
use std::io;
use std::path::PathBuf;

#[cfg(not(test))]
use crate::store::Store;
#[cfg(test)]
use tests::Store;

/// Posts one resource to the store under its name.
pub struct ResourceAdapter {
    root: PathBuf,
    name: String,
    body: String,           // the edit method replaces it
    store: OnceCell<Store>, // opened once; root never changes
}

impl ResourceAdapter {
    pub fn new(root: PathBuf, name: String, body: String) -> Self {
        Self {
            root,
            name,
            body,
            store: OnceCell::new(),
        }
    }

    /// Reads the posted payload from the store on each call.
    pub fn posted(&self) -> Option<String> {
        self.store().get(&self.name)
    }

    /// Opens the store on the first read, then lends it.
    fn store(&self) -> &Store {
        self.store.get_or_init(|| Store::open(&self.root))
    }

    /// Replaces the body. The next read of the payload encodes the new body.
    pub fn edit(&mut self, body: String) {
        self.body = body;
    }

    /// Writes the payload to the store under the name.
    pub fn post(&self) -> io::Result<()> {
        self.store().put(&self.name, &self.payload())
    }

    /// Encodes the body on each read, because the edit method replaces it.
    fn payload(&self) -> String {
        format!("{}={}", self.name, self.body.escape_default())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::cell::RefCell;
    use std::collections::BTreeMap;
    use std::path::Path;
    use std::rc::Rc;

    type Files = Rc<RefCell<BTreeMap<String, String>>>;

    /// Stands in for the store and keeps payloads in memory.
    pub(super) struct Store {
        root: PathBuf,
        files: Files,
    }

    impl Store {
        pub(super) fn open(root: &Path) -> Self {
            Self {
                root: root.to_owned(),
                files: Files::default(),
            }
        }

        fn sharing(files: &Files) -> Self {
            Self {
                root: PathBuf::new(),
                files: Rc::clone(files),
            }
        }

        pub(super) fn get(&self, name: &str) -> Option<String> {
            self.files.borrow().get(name).cloned()
        }

        pub(super) fn put(&self, name: &str, payload: &str) -> io::Result<()> {
            self.files
                .borrow_mut()
                .insert(name.to_owned(), payload.to_owned());
            Ok(())
        }
    }

    fn adapter() -> ResourceAdapter {
        ResourceAdapter {
            root: PathBuf::new(),
            name: String::from("alpha"),
            body: String::new(),
            store: OnceCell::new(),
        }
    }

    #[test]
    fn new() {
        let adapter = ResourceAdapter::new(
            PathBuf::from("root"),
            String::from("alpha"),
            String::from("body"),
        );

        assert_eq!(adapter.root, PathBuf::from("root"));
        assert_eq!(adapter.name, "alpha");
        assert_eq!(adapter.body, "body");
        assert!(adapter.store.get().is_none());
    }

    #[test]
    fn posted() {
        let files = Files::default();
        let adapter = ResourceAdapter {
            store: OnceCell::from(Store::sharing(&files)),
            ..adapter()
        };
        files.borrow_mut().insert("alpha".into(), "first".into());

        // Two reads show that the property reads the store on each call.
        let first = adapter.posted();
        assert_eq!(first.as_deref(), Some("first"));

        files.borrow_mut().insert("alpha".into(), "second".into());
        let second = adapter.posted();
        assert_eq!(second.as_deref(), Some("second"));
    }

    #[test]
    fn store() {
        let adapter = ResourceAdapter {
            root: PathBuf::from("root"),
            ..adapter()
        };

        let store = adapter.store();

        assert_eq!(store.root, PathBuf::from("root"));
    }

    #[test]
    fn post() {
        let files = Files::default();
        let adapter = ResourceAdapter {
            store: OnceCell::from(Store::sharing(&files)),
            body: String::from("body"),
            ..adapter()
        };

        let outcome = adapter.post();

        assert!(outcome.is_ok());
        assert_eq!(files.borrow().get("alpha"), Some(&"alpha=body".into()));
    }

    #[test]
    fn payload() {
        let adapter = ResourceAdapter {
            body: String::from("one\ntwo"),
            ..adapter()
        };

        let payload = adapter.payload();

        assert_eq!(payload, "alpha=one\\ntwo");
    }

    #[test]
    fn edit() {
        let mut adapter = ResourceAdapter {
            body: String::from("old"),
            ..adapter()
        };

        adapter.edit(String::from("new"));

        assert_eq!(adapter.body, "new");
    }
}
