# turbo-stream-animations demo

Minimal Rails 8 app that exercises [`firstdraft/turbo-stream-animations`](https://github.com/firstdraft/turbo-stream-animations) against a real Turbo Streams pipeline (no broadcasts, just controller-driven streams).

## What's wired up

- **Add an item** (form at top → submit) → `turbo_stream.append` → enter animation
- **Touch** (button on each card) → `turbo_stream.replace` → change animation
- **Edit** (link on each card) → `turbo_stream.replace` swaps the card for an inline edit form (no animation; the edit form opts out via the absence of `data-turbo-stream-animate`)
- **Save** in the edit form → `turbo_stream.replace` swaps the form back for the updated card → change animation
- **Cancel** in the edit form → `turbo_stream.replace` swaps the form back for the unchanged card → change animation (a known false positive; the library can't tell that nothing changed)
- **Delete** (button on each card) → `turbo_stream.remove` → exit animation, with the removal awaiting the animation to finish before the node leaves the DOM

## Running it

```bash
bundle install
npm install
bin/rails db:migrate
npm run build:css
bin/dev
```

Then visit http://localhost:3000.

The library is loaded via importmap from jsDelivr (see `config/importmap.rb`):

```ruby
pin "turbo-stream-animations",
  to: "https://cdn.jsdelivr.net/gh/firstdraft/turbo-stream-animations@main/turbo-stream-animations.js"
```

To develop against a local copy of the library, replace that line with `pin "turbo-stream-animations", to: "turbo-stream-animations.js"` and place the JS file at `vendor/javascript/turbo-stream-animations.js`.

## Where the library is referenced

- `config/importmap.rb` — pinned to the jsDelivr URL
- `app/javascript/application.js` — `import "turbo-stream-animations"`
- `app/assets/stylesheets/application.bootstrap.scss` — default phase classes (`turbo-stream-enter`, `turbo-stream-change`, `turbo-stream-exit`) with a `prefers-reduced-motion` fallback
- `app/views/items/_item.html.erb` — `data-turbo-stream-animate` on the card root opts the partial in
- `app/views/items/_edit_form.html.erb` — deliberately *omits* `data-turbo-stream-animate` so entering edit mode doesn't trigger the change animation (it's a UI state change, not a data change)

## What's deliberately simple

- No broadcasts (`broadcasts_to` model side). The library handles broadcasts identically to controller-driven streams, but adding broadcasts here would require ActionCable / SolidCable wiring that adds noise without exercising new library behavior.
- No Stimulus controllers. The library is pure listener-based, no Stimulus involved.
- Validation is minimal — just whatever Rails defaults give you. The wiring for `status: :unprocessable_content` re-rendering the edit form with errors is in `ItemsController#update`, but you'll need to add a model validation to actually trigger it.
