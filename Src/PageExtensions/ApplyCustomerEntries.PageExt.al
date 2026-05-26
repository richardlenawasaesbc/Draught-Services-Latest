pageextension 50001 "QIX Apply Customer Entries" extends "Apply Customer Entries"
{
    // AXJST00006 - Prepaid Bank Deposits
    //   09/02/04 - Added Reference No. to the form
    //   02/02/05 - Added External Document No. to the form
    layout
    {
        addafter("Global Dimension 2 Code")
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

