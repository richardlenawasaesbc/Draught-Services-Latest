tableextension 50005 "QIX Detailed Cust. Ledg. Entry" extends "Detailed Cust. Ledg. Entry"
{
    // AXJST00006 - Prepaid Bank Deposits
    //   08/31/04 - Added new field Reference No., code 20
    fields
    {
        field(50000; "QIX Reference No."; Code[20])
        {
            Caption = 'Reference No.';
            Description = 'AXJST00006';
        }
    }
}

