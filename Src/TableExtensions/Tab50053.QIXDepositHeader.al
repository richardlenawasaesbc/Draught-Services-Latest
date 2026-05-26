tableextension 50053 "QIX Deposit Header" extends "Deposit Header"
{
    fields
    {
        field(50100; "QIX NTN Bill Payment"; Boolean)
        {
            Caption = 'NTN Bill Payment';
            Editable = false;
        }
    }
}