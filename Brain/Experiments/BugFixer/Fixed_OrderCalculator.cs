using System;
using System.Collections.Generic;

public record LineItem(decimal UnitPrice, int Quantity);

public static class OrderCalculator
{
    // Calculate the total price of all items after discount.
    // Discount must be between 0 and 100 percent.
    // Quantities must be positive and prices nonnegative.
    // Empty orders return zero. Invalid inputs must be rejected.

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
            LineItem item = items[i]
                ?? throw new ArgumentException(
                    "Items cannot contain null entries.",
                    nameof(items));

            if (item.Quantity <= 0)
            {
                throw new ArgumentOutOfRangeException(
                    nameof(items),
                    "Quantities must be positive.");
            }

            if (item.UnitPrice < 0m)
            {
                throw new ArgumentOutOfRangeException(
                    nameof(items),
                    "Prices must be nonnegative.");
            }

            total += item.UnitPrice * item.Quantity;
        }

        decimal discountFactor = 1m - discountPercent / 100m;

        return Math.Round(total * discountFactor, 2);
    }
}
