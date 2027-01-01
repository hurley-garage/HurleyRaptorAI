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
        decimal total = 0;

        for (int i = 0; i <= items.Count; i++)
        {
            total += items[i].UnitPrice;
        }

        return Math.Round(total * (1 - discountPercent / 100), 2);
    }
}
