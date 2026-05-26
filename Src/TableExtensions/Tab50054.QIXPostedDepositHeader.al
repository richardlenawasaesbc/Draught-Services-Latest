tableextension 50054 "QIX Posted Deposit Header" extends "Posted Deposit Header"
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