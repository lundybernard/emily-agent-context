---
name: todo
description: >-
  Work the user's todo lists through btodo, and apply the record convention
  for orders and refills. Use when a todo list is read or changed, or the
  user names an order to track.
---

# Todo

The user's todo lists live in one directory, the `source_dir` of the btodo
config, one markdown list per file. `btodo` owns them; `btd` is the same
command. This skill holds the operating rules and the record conventions.
The commands, selectors, options, refusals and JSON schema are in the manual
that `btodo skill` prints from the installed tool. Run it and read the output
before the first command of a session. When `btodo skill` exits 2 with
`invalid choice: 'skill'`, the installed `btodo` predates the command. Report
to the user that the install is stale, and stop. Do not read a manual from a
checkout instead: only the installed tool's copy matches the version that
runs.

## Operating rules

- Run every task operation through `btodo`: `view`, `add`, `update`,
  `done`, `done --scratch`, `note`.
- The journal is immutable. Every `btodo` write appends an event that
  stays. Settle every question about an entry's content, and about any
  follow-up, before the write: ask the user, then run one `btodo` command
  that carries the whole change. A second write that adds a missed detail
  leaves two events where one belongs.
- Show the user the exact free text that the agent composes for a write:
  a `--note`, the text of a `note` command, a `--description`, or a
  `note=` attribute. Run the write only after the user confirms that
  text. Text that the user dictates verbatim does not need this
  confirmation. A wrong note stays in the journal. `btodo note` refuses
  a closed task, so no later event corrects a note on a `done`.
- Read with `btodo view`. Parse `btodo view --format json`. The text table
  is laid out for a human terminal.
- Report a due date to the user as a day count from the `date` field of
  the JSON, not as an ISO date. Write `-N days` for a date ahead,
  `due today` for today, and `N days PAST DUE` for a date behind.
  Example: `-10 days`, `-3 days`, `3 days PAST DUE`.
- Name a task to the user by its title, shortened when long, with its list
  name when that helps. The id belongs in `btodo` commands, because a
  random six-character key carries no meaning for the user.
- Close a task early when the user says it is done, without a
  confirmation question, because the user works ahead of due dates. A
  future `DUE` never blocks `done`.
- Task lines belong to `btodo`. Hand-edit a list file only to change its
  title, its comments or its parked marker; a hand-edited task line records
  no journal event.

## Order records

One shape for anything bought, prescribed or shipped. The task is the order,
`DUE` is the expected delivery, and the journal carries the numbers.

- The title starts `Order:` and names the vendor: `Order: Vendor`. Add
  the item after a hyphen when it matters: `Order: Vendor - socks`. A
  refill keeps its `Rx Refill: <name>` title. A recurring chore that places
  an order keeps its own title.
- Tag it `order`.
- The description holds item details, when they are useful. Numbers and
  dates belong in the attributes, not the description.
- The attribute keys are fixed:
  - `order_number`: the vendor's order number, recorded on the add.
  - `placed`: the order date, when it differs from the add date.
  - `shipped`: the ship date, when known.
  - `carrier` and `tracking`: the shipment.
  - `status`: a state word, such as `shipped` or `refund requested`.
  - `note`: free text, through `--note`.
- `--due` is the expected delivery date.
- Attributes ride on one event. `history` joins the events of a task under
  its id, so a later event does not repeat the number. The `completed`
  digest prints only the attributes of the close record, so the close does
  repeat it: `done --date <delivery date> --attrs 'order_number=<n>'`. The
  close date is the delivery date, so `completed` reads as a delivery log.
- Record attributes alone with `note --attrs`. `update --attrs` carries
  attributes only beside a field change, such as a new `--due`.
- Trouble rides on an update: `update --attrs 'status=<state>'` with a new
  `--due` for the follow-up. The close carries `--note` with the outcome.
- A refill is an order record with the same tracking and updates. Its
  `status` words follow the pharmacy: `requested`, `submitted`,
  `processing`, then `shipped` or `ready`. It records the number when
  ordered, `note --attrs 'order_number=<n>'`, and closes on pickup or
  delivery with `done`. The repeat reschedules the task in place.
- `btodo history <selector>` lists every number and status of a task.
- Before a `note`, `--attrs`, or `--note` write, run
  `btodo history <selector>` and reuse the keys that it shows. A new
  meaning gets its key in the fixed key list above first, because the
  journal keeps a wrong key for good.

```bash
btodo add <list> "Order: Vendor - socks" --due <date> --tags order \
    --attrs 'order_number=<n>, placed=<date>'
btodo note <id> --attrs 'status=shipped, carrier=USPS, tracking=<number>'
btodo done <id> --date <date> --attrs 'order_number=<n>'

btodo update <id> --attrs 'status=refund requested' --due <date>
btodo done <id> --note 'Refund received'

btodo note <id> --attrs 'status=requested'
btodo note <id> --attrs 'order_number=<n>, status=processing'
btodo done <id> --attrs 'order_number=<n>'
```
