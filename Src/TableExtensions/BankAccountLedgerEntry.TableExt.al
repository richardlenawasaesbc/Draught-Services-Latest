tableextension 50001 "QIX Bank Account Ledger Entry" extends "Bank Account Ledger Entry"
{
    // //CD  Add new information field
    // 
    // QIX01.036 Modify Bank Account Ledger Entry
    //   01.12
    //     20151216CST: add field "Source Document No." and add code to update "Source Document No."
    fields
    {
        field(50100; "QIX Source Document No."; Code[35])
        {
            Caption = 'Source Document No.';
        }
        field(60122; "QIX Deposit Correction"; Boolean)
        {
            Caption = 'Deposit Correction';
            Editable = false;
        }
    }

}

