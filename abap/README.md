# ADT source templates

Each file represents source to enter into the corresponding ADT repository object. These files are not an abapGit export. The `.locals.abap` content belongs in the behavior pool's local types/implementations include.

Create and activate the table and root CDS entity first. Create the behavior definition and behavior pool together, then the projection, projection behavior and service definition. Create the service binding in ADT for OData V4 Web API. Check generated metadata for the actual names.

The templates illustrate the business logic and have not been syntax-checked in an SAP system. Adapt the behavior definition and implementation to the target release's required declarations, including its application-specific authorization design, before activation. Verify the lifecycle and validation with a test tenant. The sample does not implement a production authorization model.
