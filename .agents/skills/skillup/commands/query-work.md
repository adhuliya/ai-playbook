# `query-work` / `no-query-work`

Mode: any.

- `query-work`: read-only; answer questions, make no file/state changes.
  `list-topic` is allowed. Mutating topic keywords are not. Lasts until
  `no-query-work` or session end.
- `no-query-work`: exit; changes allowed again.
