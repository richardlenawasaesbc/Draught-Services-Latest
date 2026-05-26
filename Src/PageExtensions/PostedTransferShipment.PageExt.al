pageextension 50037 "QIX Posted Transfer Shipment" extends "Posted Transfer Shipment"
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
                group("QIX Control1000000003")
                {
                    ShowCaption = false;
                    field("QIX Picked By"; "QIX Picked By")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Picked Date"; "QIX Picked Date")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                }
            }
        }
    }
}

