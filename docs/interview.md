# Interview walkthrough

## 60-second explanation

“I designed a travel approval reference project using a managed ABAP RAP business object and SAP BTP Cloud Integration. The request starts as New and can be approved or rejected. RAP validates the traveler reference and date range, persists the request in a custom table and exposes a service contract. The integration design polls approved requests, maps each one to a downstream JSON format and uses the request UUID as the upsert key. I kept custom logic in custom objects and separated integration from the application. I ran a local Python simulation and tests. The ABAP and CPI artifacts are templates that still need activation and deployment in an SAP test tenant.”

## Explain the flow

1. The consumer creates a request through the RAP service.
2. A determination initializes the status to New.
3. A save validation checks the reference and date range.
4. An approve or reject action changes the status when the request is New.
5. A scheduled Cloud Integration flow reads approved records, splits them and maps each record to JSON.
6. The downstream application upserts by UUID. Repeated polling can deliver the same record again.

## Common questions

### Why RAP?

RAP provides a business object model with behavior, validation and a service exposure path. Managed persistence fits this simple custom object.

### How does this support Clean Core?

The custom model and logic live in custom objects. The service contract separates consumers from persistence, and integration runs on BTP. Real extensions should use the released interfaces and extension options available in the target system.

### Why CPI?

Cloud Integration handles the cross-system message flow and mapping. RAP owns the business state. The example uses a scheduled read to keep the design easy to follow.

### What happens if delivery repeats?

The same request UUID is sent again. The downstream contract must upsert by that key. This is an idempotency assumption, and failures or retries still need operational handling.

### What did you actually run?

The Python simulation and unit tests run locally. The ABAP templates and Groovy mapping are provided for review. I would validate them in ADT and Cloud Integration before claiming a deployed SAP implementation.
