# PRICING.md: Items, rates and the delivery entry flow

Read after PRD.md, ARCHITECTURE.md and DATABASE.md. Where this file differs from them, THIS FILE WINS (it is newer). Task 9 (delivery entry) and the Rate List feature are built from this file.
The database changes are in `supabase/migrations/20261205000000_pricing_and_delivery_flow.sql`. After it is applied, update DATABASE.md.

## 1. Principles

- Rates are NOT fixed. They change over time, and they differ per customer depending on the deal (sometimes below the list rate).
- The Rate List only PRE-FILLS the rate. The rate is always editable in the delivery entry, and the rate used is stored on the delivery row. Changing the Rate List must NEVER change old deliveries or bills.
- Rates can have decimals (for example 16.5).
- Total = loads x quantity x rate. The database calculates `deliveries.total` (generated column). The app may show a live preview using the `decimal` package, but the saved value always comes from the database.
- "Loads" means the same details repeated: 2 loads of 4000 bricks = 8000 bricks. A load with different details is a separate entry.
- Minimum typing: dropdowns/chips for everything that has a known list, with an "Other" option where flexibility is needed.

## 2. Items

| Item | Kind | Notes |
|---|---|---|
| Ret | product | Sand. Sold by redi, zarang, tractor loads, dumper |
| Brick | product | Int. Has `mark` (factory) and `variant` = quality |
| Bajri | product | Gravel. `variant` = size |
| Purana | product | Own price list (meaning to be confirmed, see open questions) |
| Kachra | service | Waste pickup from construction sites by tractor. Not a product |

## 3. Default rate list (pre-filled, editable in the Rate List screen)

### Ret
| Measure | Rate | Redi inside |
|---|---|---|
| redi | 300 | 1 |
| zarang (vehicle load, counted and sold in redi) | 300 per redi | 1 |
| single tractor | 5,500 | 20 |
| dabala tractor (between single and double) | 8,500 | 30 |
| double tractor (= 2 single tractors) | 11,000 | 40 |
| dumper | 24,000 | not known |

### Brick
- Rate per brick, default 20. Factory cost varies (about 16 to 17), sale rate about 19 to 20. Same rate with or without delivery.
- Qualities (variant): `1 No` (best, highest price), `2 No` (red brick), `Kanker`.
- Marks (factory marks): NSR, 105, 102, 101, HZR, plus custom marks.

### Bajri
Sizes (variant): `zero`, `adha`, `pona`, `khaka`, `3/8`. ALL sizes share the same rate:
| Measure | Rate |
|---|---|
| single tractor | 5,000 |
| dabala tractor | 7,500 |
| double tractor | 10,000 |
| dumper | 22,000 (sometimes 21,000) |

### Purana
| Measure | Rate |
|---|---|
| double tractor | 5,000 |
| dumper | 10,000 |

### Kachra (service)
| Measure | Rate |
|---|---|
| single tractor | 1,500 |
| double tractor | 2,500 |

## 4. Delivery entry flow (task 9)

A step-by-step form. Each next input stays DISABLED until the previous one is filled. After a step is filled, the next input is enabled. If the user changes an earlier step, clear the steps after it.

Common steps:
1. Loads: whole number >= 1 (2, 3, 8...). Required first.
2. Item: Ret, Brick, Bajri, Purana, Kachra.
3. Then the item-specific steps below.
4. Rate: pre-filled from the rate list (item + measure), editable, decimals allowed. Under the field show a small hint with the rate given to THIS customer the last time for the same item and measure (for example "last time: 5,200"). The hint is information only. Do not pre-fill from it.
5. Customer: searchable list; a new customer can be added from there (avoid duplicates such as "Haji Abbas" and "Haji Abas").
6. Extras: date (default today, editable), vehicle (Tractor 1, Tractor 2, Dumper; leave empty if the customer picks up himself), notes (optional).
7. Live total preview, then Save.

Item-specific steps:

**Ret**
- Measure dropdown from the rate list: redi, zarang, single tractor, dabala tractor, double tractor, dumper.
- If the measure has `asks_quantity = true` (redi, zarang): ask "how many redi" (number). Store `quantity` = number of redi, `unit` = measure (`redi` or `zarang`).
- Otherwise: `quantity` = 1, `unit` = measure.

**Brick**
- Quantity per load: chips 100, 400, 1000, 4000 and "Other" (typed number).
- Mark: dropdown from table `brick_marks` and "Other" (typed). A custom mark is trimmed, UPPERCASED, inserted into `brick_marks` and then selected, so it appears in the list next time. Store it in `deliveries.mark`.
- Quality: 1 No, 2 No, Kanker. Store in `deliveries.variant`.
- `unit` = `brick`.

**Bajri**
- Size: zero, adha, pona, khaka, 3/8. Store in `deliveries.variant`.
- Measure: single tractor, dabala tractor, double tractor, dumper. `quantity` = 1.

**Purana**
- Measure from the rate list. `quantity` = 1.

**Kachra**
- Measure from the rate list (single tractor, double tractor). `quantity` = 1. Show it as a service.

Measures come from the table `item_prices` (only active rows, ordered by `sort_order`), not from hard-coded lists. The brick quantity chips and the bajri sizes may be constants in code for now.

## 5. Bill/ledger line text

- Brick: `Int 1 No, mark NSR, 4000 bricks, rate 20` (with several loads: `2 load x 4000 bricks`)
- Ret by tractor: `Ret, 2 load single tractor, rate 5500`
- Ret by redi/zarang: `Ret, 12 redi (zarang), rate 300`
- Bajri: `Bajri 3/8, 1 load double tractor, rate 10000`
- Kachra: `Kachra uthana, 1 load double tractor, rate 2500`

## 6. Rate List screen

- A screen listing every item and measure with its current rate, editable (including decimals).
- Only role `owner` can change it (RLS enforces this). Staff can see it but not edit.
- Changing a rate here changes only future pre-filled values.
- The owner can add/disable a measure and edit marks.

## 7. Open questions (do not guess, ask the owner)

1. "38 bajri" is understood as 3/8 bajri. Confirm.
2. Purana: what exactly is it? Rates for single and dabala tractor are not given. The given 5,000 is understood as double tractor.
3. Is bajri/purana also sold by redi? How many redi in a dumper?
4. Default brick rate per quality (1 No, 2 No, Kanker): currently 20 for all.
5. Is kachra also removed by dumper or in other measures?
6. Zarang: confirm it is a vehicle whose load is counted in redi.

## 8. Tasks to add to TASKS.md

- [ ] 9a. Apply migration `20261205000000_pricing_and_delivery_flow.sql` (owner approval for `supabase db push`). Update DATABASE.md.
- [ ] 9b. Delivery entry flow exactly as section 4 (replaces the old task 9 description).
- [ ] 9c. Rate List screen (owner only edits) as section 6.
- [ ] 9d. Test with real examples: 2 load x 4000 bricks x 20 = 160,000; 2 load single tractor ret = 11,000; 12 redi zarang = 3,600; kachra double tractor = 2,500.
