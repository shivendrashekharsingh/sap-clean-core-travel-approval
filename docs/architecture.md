# Architecture and Clean Core decisions

## Components

| Component | Responsibility |
| --- | --- |
| RAP managed BO | Own the request lifecycle, validate dates and expose approve/reject actions. |
| Custom table | Persist the example's request data in the application system. |
| RAP service | Publish a contract for consumers through an OData V4 binding. |
| BTP Cloud Integration | Read approved requests, map their representation and deliver them to the downstream application. |
| Downstream application | Upsert the travel record using the request UUID. |

## Lifecycle

`New (N)` can transition to `Approved (A)` or `Rejected (R)`. The actions reject requests that are no longer new. Dates must be present and the end date must be on or after the start date. A traveler reference is required.

## Clean Core rationale

The sample puts custom behavior in custom objects and exposes it through a service contract. It does not modify SAP standard objects. The integration runs separately on BTP. When a real process needs standard SAP data, choose a released interface suitable for the installed release and assess the permitted extensibility model. The sample's custom service is not an SAP-delivered API.

## Trade-offs

Managed RAP reduces persistence boilerplate for this simple object. Polling is easy to demonstrate and can repeat records or become expensive at scale. An event-driven approach may reduce polling but adds delivery-state and operational considerations. Choose based on volume, latency and available released interfaces.

## Boundaries

The repository contains source templates and a local simulation. No SAP tenant activation, service binding, iFlow deployment or end-to-end SAP execution has been performed. RAP syntax and required declarations vary by target release and must be verified in ADT. The local demo is an illustration of the rules, not a substitute for SAP runtime tests.
