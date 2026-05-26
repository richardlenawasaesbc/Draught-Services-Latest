table 70036 "QIX Beltek Signatures"
{
    // QIX01.01.01 28/05/15 1CF_MBE Upgrade to NAV2015
    //                       "Sales Signature" SubType changed to Bitmap for correct display in Signatures page

    Caption = 'Beltek Signatures';

    fields
    {
        field(10; "Invoice No."; Code[20])
        {
            Caption = 'Invoice No.';
        }
        field(20; "Customer Signature"; BLOB)
        {
            Caption = 'Customer Signature';
            Compressed = false;
            SubType = Bitmap;
        }
        field(30; "Sales Signature"; BLOB)
        {
            Caption = 'Sales Signature';
            SubType = Bitmap;
        }
    }

    keys
    {
        key(Key1; "Invoice No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnRename()
    begin
        Error('You cannot rename a signature record.');
    end;
}

