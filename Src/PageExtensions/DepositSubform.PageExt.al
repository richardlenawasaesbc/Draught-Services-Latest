pageextension 50012 "QIX Deposit Subform" extends "Deposit Subform"
{
    // //CD  Add the one new Deposit on Order field
    // 
    // AXJST00006 - Prepaid Bank Deposits
    //   08/31/04 - Added External Document No. to the form
    layout
    {
        addafter("Document Type")
        {
            field("QIX Deposit on Order"; "QIX Deposit on Order")
            {
                ApplicationArea = All;
            }
        }
        addafter("Reason Code")
        {
            field("QIX Reference No."; "QIX Reference No.")
            {
                ApplicationArea = All;
            }
        }
    }
}

