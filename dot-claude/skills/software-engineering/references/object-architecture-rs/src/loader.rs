//! A loader: a chain of properties over one raw input that never changes.

use std::cell::OnceCell;

/// Loads one thing from raw text of the form `thing:<name>`.
pub struct ThingLoader {
    raw: String,                          // the input, unmodified
    resource: OnceCell<Option<Resource>>, // costly; raw never changes
}

impl ThingLoader {
    pub fn new(raw: String) -> Self {
        Self {
            raw,
            resource: OnceCell::new(),
        }
    }

    /// Extracts the name from the resource.
    pub fn name(&self) -> Option<&str> {
        Some(&self.resource()?.name)
    }

    /// Builds the resource on the first read, then lends it.
    fn resource(&self) -> Option<&Resource> {
        self.resource
            .get_or_init(|| self.parsed().map(Resource::from))
            .as_ref()
    }

    /// Validates the raw text: the name, or `None`.
    fn parsed(&self) -> Option<&str> {
        self.raw
            .trim()
            .strip_prefix("thing:")
            .filter(|name| !name.is_empty())
    }
}

/// The record that the loader builds from valid raw text.
struct Resource {
    name: String,
}

impl From<&str> for Resource {
    /// Stands in for a costly parse of the validated text.
    fn from(parsed: &str) -> Self {
        Self {
            name: parsed.to_owned(),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn new() {
        let loader = ThingLoader::new(String::from("raw"));
        assert_eq!(loader.raw, "raw");
        assert!(loader.resource.get().is_none());
    }

    #[test]
    fn name() {
        for (case, resource, expected) in [
            (
                "valid",
                Some(Resource {
                    name: String::from("expected"),
                }),
                Some("expected"),
            ),
            ("invalid", None, None),
        ] {
            let loader = ThingLoader {
                raw: String::new(),
                resource: OnceCell::from(resource),
            };

            let name = loader.name();

            assert_eq!(name, expected, "{case}");
        }
    }

    #[test]
    fn resource() {
        for (case, raw, expected) in [
            ("valid", "thing:alpha", Some("alpha")),
            ("invalid", "alpha", None),
        ] {
            let loader = ThingLoader {
                raw: raw.to_owned(),
                resource: OnceCell::new(),
            };

            let resource = loader.resource();

            assert_eq!(
                resource.map(|resource| resource.name.as_str()),
                expected,
                "{case}"
            );
        }
    }

    #[test]
    fn parsed() {
        for (case, raw, expected) in [
            ("valid", " thing:alpha ", Some("alpha")),
            ("no prefix", "alpha", None),
            ("no name", "thing:", None),
        ] {
            let loader = ThingLoader {
                raw: raw.to_owned(),
                resource: OnceCell::new(),
            };

            let parsed = loader.parsed();

            assert_eq!(parsed, expected, "{case}");
        }
    }
}
