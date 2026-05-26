pageextension 50019 "QIX Location Card" extends "Location Card"
{
    // QIX-001607 - 20151207CST: add field "Generic Location" in General tab
    layout
    {
        addafter("Provincial Tax Area Code")
        {
            field("QIX Generic Location"; "QIX Generic Location")
            {
                ApplicationArea = All;
            }
        }
    }
}

