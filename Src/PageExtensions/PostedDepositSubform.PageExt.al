pageextension 50023 "QIX Posted Deposit Subform" extends "Posted Deposit Subform"
{
    // //CD  Add the one new Deposit on Order field
    // 
    // AXJST00006 - External Document No.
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
        addafter("Entry No.")
        {
            field("QIX Reference No."; "QIX Reference No.")
            {
                ApplicationArea = All;
            }
        }
    }
}

