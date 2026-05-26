pageextension 50061 "QIX Transfer Order" extends "Transfer Order"
{
    // AXJST00014 - Transfer Order Requirements
    //   08/31/04 - Added new tab Additional Info and fields Picked By, Picked Date
    layout
    {
        addafter("Foreign Trade")
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000004")
                {
                    ShowCaption = false;
                    field("QIX Picked By"; "QIX Picked By")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Picked Date"; "QIX Picked Date")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Beltek PO Number"; "QIX Beltek PO Number")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                }
            }
        }
    }
}

