# Shipping Calculator Requirements

Create a C# shipping calculator for an online store.

- Standard shipping costs $5 for orders below $50.
- Standard shipping is free for orders of $50 or more.
- Expedited shipping adds $10 to the standard shipping cost.
- Zero-dollar orders are valid.
- Negative order subtotals must be rejected.
- Use decimal arithmetic.

Provide a public static method named CalculateShipping
on a public class named ShippingCalculator.

The method receives a decimal subtotal and a boolean expedited
flag and returns the shipping cost as a decimal.
