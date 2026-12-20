pageextension 60531 BCRSalesOrdersExt extends "Sales Order List"
{
    actions
    {
        addlast(Processing)
        {
            action("Post & Batch Email")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Post Batch Email';
                Ellipsis = true;
                Image = PostSendTo;
                ToolTip = 'Post and Email several documents at once. A report request window opens where you can specify which documents to post & send through email.';
                trigger OnAction()
                var
                    SalesHeader: Record "Sales Header";
                    SelectionFilterManagement: Codeunit SelectionFilterManagement;
                begin
                    CurrPage.SetSelectionFilter(SalesHeader);
                    SalesHeader.SetFilter("No.", SelectionFilterManagement.GetSelectionFilterForSalesHeader(SalesHeader));
                    REPORT.RunModal(REPORT::"BCR Batch Post Sales Orders", true, true, SalesHeader);
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
