pageextension 50028 "QIX Posted Sales Credit Memo" extends "Posted Sales Credit Memo"
{
    // AXJST00003 - Customer Master
    //   08/31/04 - Added Additional Info tab to the form
    //              Added Chain Codes to the Additional Info tab of the form
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type, Blanket Order No. to the Additional Info tab
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXJSTDS00020 - Add Your Reference to Order Header
    //   12/01/04 - Added Your Reference (caption P.O. Number) to the General tab of the form
    // 
    // AXVB00020 - Installation Code
    //   20041210 - Installation Code field added to the Additional Info Tab.
    layout
    {
        modify("Your Reference")
        {
            Caption = 'P.O. Number';
            Editable = false;
        }
        addafter("No. Printed")
        {
            field("QIX Reason Code"; "Reason Code")
            {
                Editable = false;
                ApplicationArea = All;
            }
        }
        addafter("Electronic Invoice")
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000007")
                {
                    ShowCaption = false;
                    field("QIX Chain Codes"; "QIX Chain Codes")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Service Type"; "QIX Service Type")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Blanket Order No."; "QIX Blanket Order No.")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Installation Code"; "QIX Installation Code")
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }
    }
}

