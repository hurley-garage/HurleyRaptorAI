## Spock5 Code Review

### Defect 1 — Loop accesses an index past the end of the collection
- **Location:** `OrderCalculator.CalculateTotal`, `for (int i = 0; i <= items.Count; i++)`
- **Cause:** The upper bound is inclusive, but valid indices end at `items.Count - 1`.
- **Impact:** Any non-empty order reaches `items[items.Count]` and throws `ArgumentOutOfRangeException`. An empty order immediately attempts `items[0]`, violating the requirement that empty orders return zero.
- **Proposed correction:** Use `i < items.Count`.

### Defect 2 — Quantity is omitted from the total
- **Location:** `total += items[i].UnitPrice;`
- **Cause:** Only the unit price is added once per line item.
- **Impact:** Items with quantities greater than one are undercharged. The implementation does not calculate the documented order total.
- **Proposed correction:** Calculate each line as `item.UnitPrice * item.Quantity`.

### Defect 3 — Quantity validation is missing
- **Location:** Item-processing loop
- **Cause:** The implementation never checks whether `Quantity` is positive.
- **Impact:** Zero-quantity and negative-quantity line items are accepted. Negative quantities can reduce the total, and invalid input is not rejected as required.
- **Proposed correction:** Reject `item.Quantity <= 0`, preferably with `ArgumentOutOfRangeException`.

### Defect 4 — Discount percentage uses integer division
- **Location:** `1 - discountPercent / 100`
- **Cause:** `discountPercent` and `100` are integers, so division truncates before the result is combined with the decimal total.
- **Impact:** Discounts from 1 through 99 percent effectively become zero, while 100 percent becomes a factor of zero only after integer division produces `1`; the calculation is wrong for the intermediate discount range.
- **Proposed correction:** Perform decimal division, such as `1m - discountPercent / 100m`.

### Defect 5 — Discount range is not enforced
- **Location:** Start of `CalculateTotal`
- **Cause:** There is no validation that `discountPercent` is between 0 and 100 inclusive.
- **Impact:** Negative discounts increase the total, and discounts above 100 can produce an invalid negative result. Invalid input is accepted.
- **Proposed correction:** Throw `ArgumentOutOfRangeException` when `discountPercent < 0 || discountPercent > 100`.

### Defect 6 — Negative prices are accepted
- **Location:** Item-processing loop
- **Cause:** `UnitPrice` is used without checking the documented nonnegative constraint.
- **Impact:** A negative price can reduce the total and bypass the invalid-input requirement.
- **Proposed correction:** Reject `item.UnitPrice < 0m`.

### Defect 7 — Null collection is not explicitly validated
- **Location:** First access to `items.Count`
- **Cause:** The method dereferences `items` without checking for null.
- **Impact:** A null argument produces an incidental `NullReferenceException` instead of a deliberate argument-validation exception.
- **Proposed correction:** Call `ArgumentNullException.ThrowIfNull(items)` before using the collection.

### Defect 8 — Null line items can cause an incidental exception
- **Location:** `items[i].UnitPrice` and `items[i].Quantity`
- **Cause:** `LineItem` is declared as a record class, so an `IReadOnlyList<LineItem>` may contain a null element. The implementation does not check for one.
- **Impact:** A null element causes a `NullReferenceException`, rather than clearly rejecting the invalid item input.
- **Proposed correction:** Check `item` for null before reading its properties and throw an appropriate argument exception.

### Defect 9 — Rounding policy is implicit
- **Location:** `Math.Round(..., 2)`
- **Cause:** This overload uses the default `MidpointRounding.ToEven` behavior without documenting or selecting a business-specific policy.
- **Impact:** Values exactly halfway between cents may round differently from a requirement that expects away-from-zero currency rounding.
- **Proposed correction:** Establish the required policy and pass it explicitly, for example `MidpointRounding.AwayFromZero` if that is the intended rule.

### Suggested correction outline

```csharp
ArgumentNullException.ThrowIfNull(items);

if (discountPercent is < 0 or > 100)
{
    throw new ArgumentOutOfRangeException(nameof(discountPercent));
}

decimal total = 0m;

for (int i = 0; i < items.Count; i++)
{
    LineItem item = items[i]
        ?? throw new ArgumentException("Items cannot contain null entries.",
                                       nameof(items));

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
```

The review content is prepared for `Brain/Experiments/CodeReview/Spock5_CodeReview.md`. I cannot truthfully confirm filesystem persistence in this interface; after the report is saved, the handoff must be issued separately with the source and both review files attached.
