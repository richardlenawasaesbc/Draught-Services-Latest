tableextension 50012 "QIX Posted Deposit Line" extends "Posted Deposit Line"
{
    // //CD  Add the new field "Deposit on Order"
    // 
    // AXJST00006 - Prepaid Bank Deposits
    //   08/31/04 - Added Reference No., code 20
    fields
    {
        field(50000; "QIX Reference No."; Code[20])
        {
            Caption = 'Reference No.';
            Description = 'AXJST00006';
        }
        field(60100; "QIX Deposit on Order"; Boolean)
        {
            Caption = 'Deposit on Order';
            Description = 'CD';
        }
    }
}

