# SAP Clean Core Travel Approval Integration

A portfolio reference project for a travel-request approval workflow using **ABAP RAP**, **SAP BTP Integration Suite (Cloud Integration / CPI)** and a **Clean Core** extension approach.

## What is included

- `abap/` contains ADT source templates for a managed RAP business object, its projection and an OData service definition.
- `integration/` contains a Cloud Integration Groovy mapping script, example messages and an iFlow design guide.
- `demo/` and `tests/` contain a runnable, dependency-free Python simulation of the business rules and message mapping.
- `docs/` contains architecture decisions and an interview walkthrough.

**Scope:** The Python simulation is runnable locally. The ABAP templates and CPI script have not been activated or deployed in an SAP tenant. The service binding and iFlow are documented designs that require an available SAP environment and system-specific adaptation.

## Business scenario

A travel request is created with a synthetic traveler reference and a date range. It starts as **New**. An approver can approve or reject it once. Cloud Integration maps approved requests to a downstream travel record format. Repeated deliveries use the request UUID as the downstream upsert key.

```mermaid
flowchart LR
  U[Consumer] --> R[RAP business object]
  R --> D[Custom persistence]
  R --> O[OData V4 service]
  O --> C[Cloud Integration scheduled flow]
  C --> M[Map approved request]
  M --> T[Downstream travel system]
```

## Run the local demo

Use Python 3.10 or newer from the repository root.

```bash
python -m demo.run
python -m unittest discover -s tests -v
```

The demo creates synthetic requests, approves one, and prints the mapped message. It uses in-memory storage and makes no SAP or external calls.

## SAP implementation path

1. Review the target system and create the DDIC table and CDS entities from `abap/` in ADT.
2. Create the managed behavior definition, behavior pool and projection. Adapt required release-specific declarations and activate in dependency order.
3. Create an OData V4 Web API service binding for the service definition. Verify the entity set and action names in the generated metadata.
4. Build the iFlow described in `integration/IFLOW.md` in SAP Integration Suite and adapt the mapping to the actual response.
5. Verify the full flow with synthetic requests in a suitable test tenant before any production use.

## Clean Core choices

The example keeps custom logic in a RAP business object and custom table. Consumers use a published service contract. The integration flow runs on BTP and avoids modifying SAP standard objects. When extending standard SAP processes, assess released interfaces and the target release's extensibility options first. See [architecture notes](docs/architecture.md) for trade-offs.

## Interview preparation

Read the [interview walkthrough](docs/interview.md) for a short explanation, design decisions and honest boundaries of the demo.

## Further reading

- [SAP RAP learning overview](https://developers.sap.com/tutorials/abap-environment-restful-programming-model?from=abap-2)
- [SAP Cloud Integration script steps](https://help.sap.com/docs/cloud-integration/sap-cloud-integration/groovy-script?locale=en-US)
