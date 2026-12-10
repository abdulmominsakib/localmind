# On-device model search: sorting

Captured on a Redmi Note 8 Pro (1080x2340, 392dp wide) with the query `gemma`
and default filters.

## Sorting

`search_sort_before.png` is unmodified `main`, which has no sort control and a
fixed download order. `search_sort_after.png` is this branch ordered by
Trending, `search_sort_menu.png` is the menu open, and
`search_sort_full_compare.png` puts all three side by side.

The ordering really changes: `litert-community/Gemma3-1B-IT` (12,354
downloads) is second under Trending, while `turintech/gemma-4-E2B-it` (2.3M
downloads) drops out of the visible rows.

## Filter panel

`filter-bar-before.png` and `filter-bar-after.png` show the filter panel with
the Filters section expanded.

**Before:** "Include unknown sizes" and "Split models" shared one `Wrap` row.
On this width the two controls are pressed together and the switch sits flush
against the right edge.

**After:** each control gets its own row, so the labels and the switch line up
with the rest of the panel.
