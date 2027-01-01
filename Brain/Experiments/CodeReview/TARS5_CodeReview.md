## TARS5 Code Review

### Defect 1 — Off-by-one loop bound
- **Location:** `OrderCalculator.CalculateTotal`, line `for (int i = 0; i <= items.Count; i++)`
- **Cause:** The loop uses `<=` instead of `<`, causing one iteration beyond the final valid index.
- **Impact:** Every non-null order throws `ArgumentOutOfRangeException` when `i == items.Count`. An empty order also throws instead of returning zero.
- **Proposed correction:** Change the condition to `i < items.Count`.

### Defect 2 — Quantity is ignored
- **Location:** `total += items[i].UnitPrice;`
- **Cause:** The calculation adds each unit price once rather than multiplying it by `LineItem.Quantity`.
- **Impact:** Orders with quantities greater than one are undercharged. A zero quantity is also not rejected as required.
- **Proposed correction:** Add `items[i].UnitPrice * items[i].Quantity` and validate that `Quantity > 0`.

### Defect 3 — Discount percentage is calculated using integer division
- **Location:** `discountPercent / 100`
- **Cause:** Both operands are integers, so the division truncates before being applied to the decimal total.
- **Impact:** Discounts from 1% through 99% are treated as 0%; 100% is treated as 1. The returned total is therefore incorrect for almost all valid discounts.
- **Proposed correction:** Convert before division, for example:
  `decimal discountFactor = 1m - discountPercent / 100m;`

### Defect 4 — Discount range is not validated
- **Location:** `CalculateTotal`, before the calculation
- **Cause:** No check enforces the documented range of 0 through 100 inclusive.
- **Impact:** Negative discounts can increase the total, and discounts over 100% can produce a negative total. Invalid inputs are accepted.
- **Proposed correction:** Reject values outside the range, for example with `ArgumentOutOfRangeException`.

### Defect 5 — Item prices are not validated
- **Location:** Item-processing loop
- **Cause:** No check enforces the documented nonnegative-price requirement.
- **Impact:** Negative prices are accepted and can reduce the order total. Invalid input is not rejected.
- **Proposed correction:** Validate each `UnitPrice >= 0`; reject negative values with an appropriate argument exception.

### Defect 6 — Null item collection is not validated
- **Location:** `items.Count`
- **Cause:** The method dereferences `items` without checking for null.
- **Impact:** A null collection produces an incidental `NullReferenceException` rather than an intentional argument-validation failure. The input contract is not clearly enforced.
- **Proposed correction:** Use `ArgumentNullException.ThrowIfNull(items)` before accessing the collection.

### Defect 7 — Rounding mode is implicit
- **Location:** `Math.Round(total * (1 - discountPercent / 100), 2)`
- **Cause:** The overload does not specify a midpoint rounding strategy and therefore uses the runtime default (`MidpointRounding.ToEven`).
- **Impact:** Half-cent results may differ from business expectations if the application requires conventional away-from-zero currency rounding.
- **Proposed correction:** Confirm the required policy and pass it explicitly, such as `MidpointRounding.AwayFromZero` if that is the intended rule.

### Recommended corrected implementation

```csharp
public static decimal CalculateTotal(
    IReadOnlyList<LineItem> items, int discountPercent)
{
    ArgumentNullException.ThrowIfNull(items);

    if (discountPercent is < 0 or > 100)
    {
        throw new ArgumentOutOfRangeException(nameof(discountPercent));
    }

    decimal total = 0m;

    for (int i = 0; i < items.Count; i++)
    {
        LineItem item = items[i];

        if (item.Quantity <= 0)
        {
            throw new ArgumentOutOfRangeException(nameof(items),
                "Quantities must be positive.");
        }

        if (item.UnitPrice < 0m)
        {
            throw new ArgumentOutOfRangeException(nameof(items),
                "Prices must be nonnegative.");
        }

        total += item.UnitPrice * item.Quantity;
    }

    decimal discountFactor = 1m - discountPercent / 100m;
    return Math.Round(total * discountFactor, 2);
}
```
