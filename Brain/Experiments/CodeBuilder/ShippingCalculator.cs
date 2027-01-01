using System;

public static class ShippingCalculator
{
    public static decimal CalculateShipping(decimal subtotal, bool expedited)
    {
        if (subtotal < 0m)
        {
            throw new ArgumentOutOfRangeException(
                nameof(subtotal),
                subtotal,
                "Order subtotal cannot be negative.");
        }

        decimal shippingCost = subtotal < 50m ? 5m : 0m;

        if (expedited)
        {
            shippingCost += 10m;
        }

        return shippingCost;
    }
}
