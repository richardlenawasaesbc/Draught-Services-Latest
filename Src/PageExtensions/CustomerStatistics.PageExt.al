pageextension 50011 "QIX Customer Statistics" extends "Customer Statistics"
{
    // //CD  Add Deposit Balance to form
    layout
    {
        addafter("Balance (LCY)")
        {
            field("QIX Deposit Balance ($)"; "QIX Deposit Balance ($)")
            {
                ApplicationArea = All;
            }
        }
    }
}

