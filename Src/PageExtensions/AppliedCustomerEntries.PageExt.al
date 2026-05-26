pageextension 50000 "QIX Applied Customer Entries" extends "Applied Customer Entries"
{
    // AXJSTDS00006 -
    //   2005/02/03 - Added External Document No. and Reference No. to the form
    layout
    {
        addafter("Reason Code")
        {
            field("QIX External Document No."; "External Document No.")
            {
                ApplicationArea = All;
            }
            field("QIX Reference No."; "QIX Reference No.")
            {
                ApplicationArea = All;
            }
        }
    }
}

