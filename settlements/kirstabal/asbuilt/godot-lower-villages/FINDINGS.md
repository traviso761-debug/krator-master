# As-built findings (godot/tests/xa_asbuilt_probe.gd)

The packs as drawn against xanadu-rooms.json and XaFurnish.plan_lot; codes as tools/asbuilt/README.md.

| unit | rooms | pieces | H | D | R | U | P | F |
|---|---|---|---|---|---|---|---|---|
| xa_dairy#0 | 2 | 6 | 0 | 0 | 0 | 0 | 0 | 0 |
| xa_farmhouse#0 | 6 | 21 | 1 | 0 | 0 | 1 | 0 | 0 |
| xa_watermill#0 | 2 | 8 | 0 | 2 | 1 | 0 | 0 | 0 |
| xa_warehouse#0 | 3 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| xa_workshop#0 | 3 | 13 | 0 | 0 | 0 | 0 | 0 | 0 |
| xa_shops#0 | 5 | 27 | 5 | 0 | 0 | 0 | 0 | 0 |
| xa_shop_turk_a#0 | 6 | 36 | 0 | 0 | 0 | 0 | 0 | 0 |

- **H** xa_farmhouse#0 xa_farmhouse.house.kitchen: floor: record 0.60, drawn [0.6, 0.6, 0.97, 0.6, 0.6] (at [-3.85, 0.6, -5.45])
- **U** xa_farmhouse#0 : 9 m2 no room claims at y 0.00, x 3..12 z -4..-3 (at [7.0, 0.0, -4.0])
- **D** xa_watermill#0 xa_watermill.house.workshop: door xa_watermill.house.door.0 to xa_watermill.house.store: drawn structure in the way at 0.55 m (at [0.0, 3.4, -0.85])
- **D** xa_watermill#0 xa_watermill.house.store: door xa_watermill.house.door.0 to xa_watermill.house.workshop: drawn structure in the way at 0.48 m (at [0.0, 3.4, -1.15])
- **R** xa_watermill#0 xa_watermill.house.store: no walk from a way out reaches it (at [-2.77, 2.4, -3.23])
- **H** xa_shops#0 xa_shops.row.shop: floor: record 0.00, drawn [0.4, 0.4, 0.4, 0.4, 0.4] (at [-3.19, 0.0, 0.0])
- **H** xa_shops#0 xa_shops.row.shop2: floor: record 0.00, drawn [0.4, 0.4, 0.4, 0.4, 0.4] (at [3.99, 0.0, 1.34])
- **H** xa_shops#0 xa_shops.row.shop2: ceiling: record 3.40, drawn [3.31, 3.4, 3.4, 2.79, 2.79] (at [3.99, 3.4, 1.34])
- **H** xa_shops#0 xa_shops.row.shop3: floor: record 0.00, drawn [0.4, 0.4, 0.4, 0.4, 0.4] (at [3.99, 0.0, -2.04])
- **H** xa_shops#0 xa_shops.row.living: floor: record 3.65, drawn [3.65, nan, 3.28, 3.65, 3.65] (at [-2.76, 3.65, -1.3])
