tableextension 50004 "QIX Customer Posting Group" extends "Customer Posting Group"
{
    // //CD Added new field for the Deposit Account
    fields
    {
        field(60100; "QIX Deposit Account"; Code[20])
        {
            Caption = 'Deposit Account';
            Description = 'CD';
            TableRelation = "G/L Account";
        }
    }
}

