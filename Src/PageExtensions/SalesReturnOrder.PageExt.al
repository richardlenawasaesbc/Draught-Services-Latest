pageextension 50060 "QIX Sales Return Order" extends "Sales Return Order"
{
    // AXVB00020 - Installation Code
    //   20041210 - Installation Code field added to the form
    layout
    {
        addafter("Responsibility Center")
        {
            field("QIX Installation Code"; "QIX Installation Code")
            {
                ApplicationArea = All;
            }
        }
    }
}

