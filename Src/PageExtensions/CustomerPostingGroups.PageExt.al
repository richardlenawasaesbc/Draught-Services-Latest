pageextension 50010 "QIX Customer Posting Groups" extends "Customer Posting Groups"
{
    // //CD  Add the Deposit Account field next to the Receivable Account No.
    layout
    {
        addafter("Receivables Account")
        {
            field("QIX Deposit Account"; "QIX Deposit Account")
            {
                ApplicationArea = All;
            }
        }
    }
}

