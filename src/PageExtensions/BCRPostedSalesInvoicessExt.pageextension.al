pageextension 60532 BCRPostedSalesInvoicessExt extends "Posted Sales Invoices"
{
    actions
    {
        addlast(Processing)
        {
            action(EmailSelectedInvoices)
            {
                ApplicationArea = All;
                ToolTip = 'Sends the selected posted sales invoices by email. Invoices that have already been emailed are skipped.';
                Caption = 'Email Selected Invoices';
                Image = Email;
                trigger OnAction()
                var
                    SalesInvHeader: Record "Sales Invoice Header";
                    SalesPostEmail: Codeunit "BCR Sales-Post Email";
                begin
                    CurrPage.SetSelectionFilter(SalesInvHeader);
                    SalesPostEmail.SendSelectedPostedInvoices(SalesInvHeader);
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
