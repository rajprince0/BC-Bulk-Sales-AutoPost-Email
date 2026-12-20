codeunit 60510 "BCR Sales-Post Email"
{
    TableNo = "Sales Header";
    Permissions = tabledata "Sales Invoice Header" = rm;
    trigger OnRun()
    begin
        SalesHeader.Copy(Rec);
        Code();
        Rec := SalesHeader;
    end;
    var
        SalesHeader: Record "Sales Header";
        SalesInvHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        HideMailDialog: Boolean;
        PostAndSaveInvoiceQst: Label 'Do you want to post and save the %1?';
        NotSupportedDocumentTypeSavingErr: Label 'The %1 is not posted because saving document of type %1 is not supported.';
    local procedure "Code"()
    var
        HideDialog: Boolean;
        IsHandled: Boolean;
        EmailAlreadySent: Boolean;
    begin
        HideDialog := false;
        IsHandled := false;
        OnBeforePostAndEMail(SalesHeader, HideDialog, IsHandled, HideMailDialog);
        if IsHandled then
            exit;
        OnAfterConfirmPost(SalesHeader);
        CODEUNIT.Run(CODEUNIT::"Sales-Post", SalesHeader);
        OnAfterPostAndBeforeSend(SalesHeader);
        Commit();
        SendDocumentReport(SalesHeader);
        OnAfterPostAndSend(SalesHeader);
    end;
    local procedure SendDocumentReport(var SalesHeader: Record "Sales Header")
    var
        BatchEmailCounter: Codeunit "BCR Batch Email Counter";
        PostedInvoiceNo: Code[20];
    begin
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Order then
            exit;
        Clear(SalesInvHeader);
        OnSendDocumentReportOnBeforeSendInvoice(SalesInvHeader);
        PostedInvoiceNo := SalesHeader."Last Posting No.";
        if PostedInvoiceNo = '' then begin
            BatchEmailCounter.IncrementEmailFailed();
            exit;
        end;
        if not SalesInvHeader.Get(PostedInvoiceNo) then begin
            BatchEmailCounter.IncrementEmailFailed();
            exit;
        end;
        SalesInvHeader.SetRecFilter();
        if AfterPostSendEmail(SalesInvHeader) then
            BatchEmailCounter.IncrementSent()
        else
            BatchEmailCounter.IncrementEmailFailed();
    end;
    procedure InitializeFrom(NewHideMailDialog: Boolean)
    begin
        HideMailDialog := NewHideMailDialog;
    end;
    local procedure ConfirmPostAndDistribute(var SalesHeader: Record "Sales Header"): Boolean
    var
        ConfirmManagement: Codeunit "Confirm Management";
    begin
        exit(ConfirmManagement.GetResponseOrDefault(StrSubstNo(PostAndSaveInvoiceQst, SalesHeader."Document Type"), true));
    end;
    local procedure ErrorPostAndDistribute(var SalesHeader: Record "Sales Header")
    var
        NotSupportedDocumentType: Text;
    begin
        NotSupportedDocumentType := NotSupportedDocumentTypeSavingErr;
        Error(NotSupportedDocumentType, SalesHeader."Document Type");
    end;
    procedure AfterPostSendEmail(var SalesInvoiceHeaderEmail: Record "Sales Invoice Header"): Boolean
    begin
        exit(SendPostedInvoiceEmail(SalesInvoiceHeaderEmail));
    end;
    procedure SendSelectedPostedInvoices(var SelectedSalesInvHeader: Record "Sales Invoice Header")
    var
        SalesInvHeader: Record "Sales Invoice Header";
        SelectedInvoiceCount: Integer;
        SentInvoiceCount: Integer;
        EligibleInvoiceCount: Integer;
        FailedInvoiceCount: Integer;
        AlreadySentCount: Integer;
        ConfirmSendQst: Label '%1 invoice(s) are eligible to be emailed. %2 invoice(s) have already been emailed and will be skipped. Do you want to continue?';
        NothingToSendMsg: Label 'All %1 selected invoice(s) have already been emailed. Nothing was sent.';
        CompletedMsg: Label '\%1 invoice email(s) were sent, \%2 invoice(s) had already been emailed, and \%3 invoice(s) could not be emailed.';
    begin
        if SelectedSalesInvHeader.IsEmpty() then
            exit;
        SelectedInvoiceCount := SelectedSalesInvHeader.Count();
        if SelectedSalesInvHeader.FindSet() then
            repeat
                if SelectedSalesInvHeader."BCR Is E-mail Sent" then
                    AlreadySentCount += 1
                else
                    EligibleInvoiceCount += 1;
            until SelectedSalesInvHeader.Next() = 0;
        if EligibleInvoiceCount = 0 then begin
            Message(NothingToSendMsg, SelectedInvoiceCount);
            exit;
        end;
        if not Confirm(ConfirmSendQst, false, EligibleInvoiceCount, AlreadySentCount) then
            exit;
        if SelectedSalesInvHeader.FindSet() then
            repeat
                SalesInvHeader.Reset();
                if SalesInvHeader.Get(SelectedSalesInvHeader."No.") then begin
                    if not SalesInvHeader."BCR Is E-mail Sent" then begin
                        if SendPostedInvoiceEmail(SalesInvHeader) then
                            SentInvoiceCount += 1
                        else
                            FailedInvoiceCount += 1;
                    end;
                end else
                    FailedInvoiceCount += 1;
            until SelectedSalesInvHeader.Next() = 0;
        Message(CompletedMsg, SentInvoiceCount, AlreadySentCount, FailedInvoiceCount);
    end;
    local procedure SendPostedInvoiceEmail(SalesInvoiceHeaderEmail: Record "Sales Invoice Header"): Boolean
    var
        Customer: Record Customer;
        SingleSalesInvHeader: Record "Sales Invoice Header";
        Email: Codeunit Email;
        EmailMessage: Codeunit "Email Message";
        TempBlobAttach: Codeunit "Temp Blob";
        SalesInvoiceReport: Report "Standard Sales - Invoice";
        AttachmentInStream: InStream;
        AttachmentOutStream: OutStream;
        Body: Text;
        AttachmentFileName: Text;
        CustomerEmailAddress: Text;
    begin
        SingleSalesInvHeader.Reset();
        if not SingleSalesInvHeader.Get(SalesInvoiceHeaderEmail."No.") then
            exit(false);
        if SingleSalesInvHeader."BCR Is E-mail Sent" then
            exit(false);
        SingleSalesInvHeader.SetRecFilter();
        CustomerEmailAddress := GetInvoiceEmailAddresses(SingleSalesInvHeader);
        if CustomerEmailAddress = '' then
            exit(false);
        TempBlobAttach.CreateOutStream(AttachmentOutStream);
        SalesInvoiceReport.SetTableView(SingleSalesInvHeader);
        SalesInvoiceReport.SaveAs('', ReportFormat::Pdf, AttachmentOutStream);
        if not TempBlobAttach.HasValue() then
            exit(false);
        TempBlobAttach.CreateInStream(AttachmentInStream);
        Body := 'Please find your sales invoice attached.';
        AttachmentFileName := StrSubstNo('Sales Invoice_%1.pdf', SingleSalesInvHeader."No.");
        EmailMessage.Create(CustomerEmailAddress, GetSubject(SingleSalesInvHeader."No."), Body, true);
        EmailMessage.AddAttachment(AttachmentFileName, 'application/pdf', AttachmentInStream);
        if not Email.Send(EmailMessage, Enum::"Email Scenario"::"Sales Invoice") then
            exit(false);
        SingleSalesInvHeader."BCR Is E-mail Sent" := true;
        SingleSalesInvHeader.Modify();
        exit(true);
    end;
    local procedure GetInvoiceEmailAddresses(SalesInvHeader: Record "Sales Invoice Header"): Text
    var
        InvoiceCustomer: Record Customer;
        SellToCustomer: Record Customer;
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        EmailAddresses: Text;
    begin
        if SalesInvHeader."Bill-to Customer No." <> '' then begin
            if InvoiceCustomer.Get(SalesInvHeader."Bill-to Customer No.") then
                AddEmailAddress(EmailAddresses, InvoiceCustomer."E-Mail");
        end else
            if SalesInvHeader."Sell-to Customer No." <> '' then
                if InvoiceCustomer.Get(SalesInvHeader."Sell-to Customer No.") then
                    AddEmailAddress(EmailAddresses, InvoiceCustomer."E-Mail");
        if SalesInvHeader."Sell-to Customer No." <> '' then
            if SellToCustomer.Get(SalesInvHeader."Sell-to Customer No.") then
                if SellToCustomer."Salesperson Code" <> '' then
                    if SalespersonPurchaser.Get(SellToCustomer."Salesperson Code") then
                        AddEmailAddress(EmailAddresses, SalespersonPurchaser."E-Mail");
        exit(EmailAddresses);
    end;
    local procedure AddEmailAddress(var EmailAddresses: Text; NewEmailAddress: Text)
    begin
        NewEmailAddress := NewEmailAddress.Trim();
        if NewEmailAddress = '' then
            exit;
        if EmailAddresses = '' then
            EmailAddresses := NewEmailAddress
        else
            EmailAddresses += ';' + NewEmailAddress;
    end;
    local procedure GetSubject(No_: Code[20]): Text
    var
        SubTxt: Label 'Sales Invoice %1';
    begin
        exit(StrSubstNo(Subtxt, No_));
    end;
        [IntegrationEvent(false, false)]
    local procedure OnAfterConfirmPost(SalesHeader: Record "Sales Header")
    begin
    end;
    [IntegrationEvent(false, false)]
    local procedure OnAfterPostAndSend(var SalesHeader: Record "Sales Header")
    begin
    end;
    [IntegrationEvent(false, false)]
    local procedure OnAfterPostAndBeforeSend(var SalesHeader: Record "Sales Header")
    begin
    end;
    [IntegrationEvent(false, false)]
    local procedure OnBeforePostAndEMail(var SalesHeader: Record "Sales Header"; var HideDialog: Boolean; var IsHandled: Boolean; var HideMailDialog: Boolean)
    begin
    end;
    [IntegrationEvent(false, false)]
    local procedure OnSendDocumentReportOnBeforeSendInvoice(var SalesInvoiceHeader: Record "Sales Invoice Header")
    begin
    end;
}
