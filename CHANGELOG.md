# Changelog

## 2.0.0

- Liquidum no longer depends on kramdown and kramdown-parser-gfm. Its own
  code never used them: `Liquidum.render(source, filter: "markdown")` passes
  the result to the Markdown library Tilt finds, which was kramdown only
  because Liquidum installed it. An app that renders with `filter: "markdown"`
  adds a Markdown gem Tilt supports itself (`kramdown`, or `commonmarker`, …).

## 1.5.1

- The `helper` tag calls only a route's `_path` or `_url` helper and the view
  helpers in `config.helpers` (formatting ones by default; a host adds its
  own), with `public_send`. It called any method by name before, of the tag
  or the view, `instance_eval` too: whoever wrote a template could run Ruby.
  Any other name is a `Liquid::ArgumentError`.

## 1.5.0

- `Liquidum::Conditions`: rules on Liquid variables, met with all or any of
  them, as Nuntius and Adiuvo each had their own (`Nuntius::Conditions`,
  `Adiuvo::Conditions`).
- The same in the browser, `app/javascript/liquidum/conditions.js`, pinned as
  `liquidum/conditions` for an app with importmap-rails. Both are tested with
  the same cases.

## Unreleased

- `config.translation_scope` gives the scope of the `t` filter's keys that
  start with a dot, from the Liquid context. Those keys had no scope before.
- The `t` filter translates with the app's own translations when
  `config.i18n_store` isn't set, instead of failing.
- The sandbox works again: a `liquidum_sandboxes` migration makes the
  template and context `text` (copy it in with
  `bin/rails liquidum:install:migrations`), Render no longer saves, a context
  that isn't a JSON object is an error on the form, and its pages and the
  conversions page are translated (English and Dutch).
- Routes only for the actions that exist: no `show` or `destroy` for the
  sandbox, only `index` and `create` for conversions, and no `render_only`
  route.
- The sandbox no longer needs the responders gem.

- Allow Liquid 5.4 and later (up to 6).
- Drops describe their variables for editors: `Drop.variables`, the
  `describe` DSL, and `GET /liquidum/variables` with signed roots
  (`Liquidum::Variables`). See "Variables for editors" in the README.
- `config.parent_controller` chooses the controller Liquidum's controllers
  inherit from.
- Removed `GET /liquidum/completions`; `/liquidum/variables` replaces it.
