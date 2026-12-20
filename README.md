# Bulk Sales AutoPost Email

Use the order list batch action or select posted invoices for email. The sample substitutes Standard Sales - Invoice, a plain message and a new sent flag. Commercial and pro forma reports and bespoke HTML are excluded. The flag starts false even for invoices emailed elsewhere. Use only a sandbox with an isolated test mailbox and synthetic customer and salesperson addresses. Verify failed posting, missing recipients, retry, job queue and duplicate handling. Sending can succeed before a database rollback.


## Sandbox review

Open this folder in VS Code. The manifest assumes BC 26 and runtime 15 because the source manifest was absent. Match versions and IDs to the sandbox, download symbols, build and verify event signatures, permissions and page controls. Test with synthetic data in a clean company. Source draft only, no AL compilation or runtime tests performed.

Use one sample at a time. Some projects intentionally include the same supporting objects. Avoid installing over any existing application. Check redistribution rights for all adapted material before publication. No license is assumed.

## Object inventory

The sample permission set covers custom objects only. Existing Business Central permissions still apply. Review access to posting, email and update reports before assignment. Rebate setup data is read-only in this permission set.

| Type | ID | Name |
|---|---:|---|
| codeunit | 60509 | BCR Batch Email Counter |
| codeunit | 60513 | BCR Sales Batch Post Mgt. |
| codeunit | 60510 | BCR Sales-Post Email |
| pageextension | 60532 | BCRPostedSalesInvoicessExt |
| pageextension | 60531 | BCRSalesOrdersExt |
| report | 60508 | BCR Batch Post Sales Orders |
| tableextension | 60720 | BCR Invoice Delivery |
| permissionset | 60908 | BCR SAE 60908 |
