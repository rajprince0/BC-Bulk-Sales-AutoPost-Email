# Bulk Sales Posting and Invoice Email

![Business Central](https://img.shields.io/badge/Dynamics_365-Business_Central-0078D4)
![AL](https://img.shields.io/badge/Language-AL-00897B)
![Version](https://img.shields.io/badge/BC-26.0+-blue)
![Runtime](https://img.shields.io/badge/Runtime-15.0-green)

Post sales orders in batches and email invoice PDFs from Business Central. Users can also select existing posted invoices for delivery without posting the orders again.

## Build and installation

[Application manifest](app.json) · [AL source](src) · [Report an issue](https://github.com/rajprince0/BC-Bulk-Sales-AutoPost-Email/issues)

1. Open the folder containing `app.json` in VS Code with the AL Language extension. The manifest targets Business Central 26.0 and AL runtime 15.0.
2. Configure your local sandbox connection, run **AL: Download Symbols** and build with **Ctrl+Shift+B**. Keep tenant details, credentials and generated packages out of Git.
3. Check for conflicting object and field IDs before publishing to an isolated sandbox. Assign the required permissions and use sample data. Configure a test mailbox before running either action.

## Choose a workflow

| Starting page | Action | When to use it |
| --- | --- | --- |
| Sales Orders | **Post Batch Email** | Process a batch of orders and email the resulting invoices. |
| Posted Sales Invoices | **Email Selected Invoices** | Send selected invoices that already exist. |

## Before sending

- Configure the **Sales Invoice** email scenario with an isolated test mailbox.
- Use synthetic customers and salespeople. Review bill-to, sell-to and salesperson email addresses before testing because the recipient logic can include multiple addresses.
- Check the standard **Standard Sales - Invoice** report layout. The sample uses this report for the attachment and a simple message body. Custom pro forma and commercial invoice layouts are outside the sample.

## Example batch

1. Create two test sales orders. Give one customer a valid test recipient and leave all recipient sources empty for the other.
2. Select the orders, choose **Post Batch Email** and review invoice, date and discount options before confirming.
3. Compare the posting results with the posted invoices, the email results and the test inbox.
4. If an invoice exists but email failed, correct its recipient setup and use **Email Selected Invoices**. Check the sent history first to avoid duplicates.

## What the sent flag means

**Is E-mail Sent** tracks successful sends through this extension. It starts clear for existing invoices, including invoices previously emailed through another process. A clear flag alone is insufficient evidence that a customer has never received the invoice.

## Technical overview

The batch management codeunit handles posting parameters and approval checks. The email codeunit prepares the PDF, builds the recipient list and sends through the Sales Invoice scenario. A separate counter tracks batch outcomes.

Test a blocked posting, a missing recipient, an email failure and a previously flagged invoice separately. Confirm that a failed email does not lead to a second posting.

## Author and resources

**Rajesh Gan** · Microsoft Certified Trainer (MCT)  
[Business Central with Raj](https://businesscentralwithraj.com/) · [More AL projects](https://github.com/rajprince0?tab=repositories) · [Business Central documentation](https://learn.microsoft.com/dynamics365/business-central/)

This educational sample requires validation against your Business Central version, installed extensions and business rules. The checks above are suggested tests, not a record of completed testing.
