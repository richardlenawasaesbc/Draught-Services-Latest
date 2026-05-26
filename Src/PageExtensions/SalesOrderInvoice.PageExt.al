pageextension 50050 "QIX Sales Order Invoice" extends "Sales Order Invoice"
{
    // AXJST00003 - Customer Master
    //   08/31/04   Added new tab Additional Info
    //            - Added Chain Codes to the Additional Info tab of the form
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type, Blanket Order No., Applies-to Doc. Type, Applies-to Doc. No.
    //              to the Additional Info tab
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    layout
    {
        addafter("Currency Code")
        {
            field("QIX Reason Code"; "Reason Code")
            {
                Editable = false;
                ApplicationArea = All;
            }
        }
        addafter(Invoicing)
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000008")
                {
                    ShowCaption = false;
                    field("QIX Chain Codes"; "QIX Chain Codes")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Service Type"; "QIX Service Type")
                    {
                        Editable = false;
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
                field("QIX Applies-to Doc. Type"; "Applies-to Doc. Type")
                {
                    ApplicationArea = All;
                }
                field("QIX Applies-to Doc. No."; "Applies-to Doc. No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

