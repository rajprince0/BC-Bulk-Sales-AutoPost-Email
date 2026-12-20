tableextension 60720 "BCR Invoice Delivery" extends "Sales Invoice Header"
{
    fields
    {
        field(60720; "BCR Is E-mail Sent"; Boolean)
        {
            Caption = 'Is E-mail Sent';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}
