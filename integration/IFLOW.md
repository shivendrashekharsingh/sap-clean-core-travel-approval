# Cloud Integration iFlow design

This is a build guide for SAP Integration Suite Cloud Integration. It is not an exported or deployed iFlow.

## Flow

1. Start with a timer and use an OData V4 receiver call to read the RAP Requests entity set, filtering for `Status eq 'A'`. Confirm the actual service URL, entity set and filter syntax from the binding metadata.
2. Follow the service's continuation links until all pages are read. Process each page's `value` array. A sample response is in `examples/rap-response.json`.
3. Split the array into individual JSON objects. Pass each object to `map-approved.groovy`.
4. Send the resulting JSON to the downstream travel application using its documented upsert operation keyed by `requestId`.
5. Record processing outcomes for operations. Route failed messages for review and retry according to the target application's delivery contract.

## Delivery semantics

The reference design polls all approved requests. A repeated poll may redeliver the same request. The downstream system must upsert by `requestId` for the example's idempotency assumption to hold. This does not guarantee exactly-once delivery. For a high-volume implementation, evaluate a released change feed or event mechanism and durable processing state with the target system team.

## Verification

Use the sample JSON messages to check the mapping in an available Cloud Integration test environment. Verify an empty result page, multiple pages, a missing required field, a downstream failure and a repeated delivery. Confirm the target's actual response and retry behavior before deployment.
