tableextension 50018 "QIX Return Receipt Header" extends "Return Receipt Header"
{
    // AXVB00020 - Installation Code
    //   20041210 - Added new field Installation Code, code 10
    fields
    {
        field(50003; "QIX Installation Code"; Code[10])
        {
            Caption = 'Installation Code';
            Description = 'AXVB00020';
            Editable = false;
        }
    }
}

