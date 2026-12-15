# Database

## Linked project

- Project: `mobile app`
- Project ref: `wvjywzzywmvwlwtikqrs`
- Environment: production-linked test project

## V1 baseline

The linked project retains the seven V1 migrations and the existing public
business tables. Application business rows were removed before V2 work:

- `customers`
- `deliveries`
- `payments`
- `profiles`
- `vehicles`
- `items`
- `item_prices`
- `brick_marks`
- `payment_allocations`
- `payment_allocation_reversals`

## Phase 2

- No additive schema migration was required for email/password shell auth.
- Existing V1 RLS policies remain in place and business tables permit access
  only to authenticated users.
- One QA auth user was created for testing: `qa@sadaqat.test`.
- The QA profile role is `owner`.
- The QA account is testing data only.
