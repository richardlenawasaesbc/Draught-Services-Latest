pageextension 50014 "QIX General Ledger Entries" extends "General Ledger Entries"
{
    // AX00007JST - Add Tax Arec Code to the form
    //   20060223 - Added Tax Areac Code to the form
    layout
    {
        addafter("Additional-Currency Amount")
        {
            field("QIX Tax Area Code"; "Tax Area Code")
            {
                Visible = false;
                ApplicationArea = All;
            }
        }
    }
}

