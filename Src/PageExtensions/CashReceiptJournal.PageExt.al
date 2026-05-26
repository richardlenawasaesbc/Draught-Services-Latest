pageextension 50006 "QIX Cash Receipt Journal" extends "Cash Receipt Journal"
{
    // //CD  Customer Deposits  Added the boolean field called Deposit
    // //CD37.02  Make Sales Order No. visible on form
    layout
    {
        addafter("Document Type")
        {
            field("QIX Deposit"; "QIX Deposit")
            {
                ApplicationArea = All;
            }
        }
        addafter("Direct Debit Mandate ID")
        {
            field("QIX Sales Order No."; "QIX Sales Order No.")
            {
                ApplicationArea = All;
            }
        }
    }
}

