pageextension 50013 "QIX DetailedCustLedgEntries" extends "Detailed Cust. Ledg. Entries"
{
    // AXJST00006 - Prepaid Bank Deposit
    //   09/01/04 - Add Reference No. to the form
    layout
    {
        addafter("Reason Code")
        {
            field("QIX Reference No."; "QIX Reference No.")
            {
                ApplicationArea = All;
            }
        }
    }
}

