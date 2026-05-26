tableextension 50014 "QIX Purch. Cr. Memo Hdr." extends "Purch. Cr. Memo Hdr."
{
    // AXJST00021 - Approved By on Purchase Order
    //   09/01/04 - Added new fields Approved By and Approved Date
    fields
    {
        field(50000; "QIX Approved By"; Code[50])
        {
            Caption = 'Approved By';
            Description = 'AXJST00021';
            Editable = false;
            TableRelation = "User Setup";
        }
        field(50001; "QIX Approval Date"; Date)
        {
            Caption = 'Approval Date';
            Description = 'AXJST00021';
            Editable = false;
        }
    }
}

