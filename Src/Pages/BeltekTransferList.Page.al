page 70029 "QIX Beltek Transfer List"
{
    // UPG2015 2015-11-20 1CF_PRA Upgrade to NAV2015
    //                              Changed Code
    //                                <Action1102631019> - OnAction()

    Caption = 'Route Admin. Truck To Truck Transfers';
    CardPageID = "QIX Beltek Transfer Order Card";
    PageType = List;
    SourceTable = "QIX Beltek Transfers";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                ShowCaption = false;
                field("Route No."; "Route No.")
                {
                    ApplicationArea = All;
                }
                field("From Location"; "From Location")
                {
                    ApplicationArea = All;
                }
                field("To Location"; "To Location")
                {
                    ApplicationArea = All;
                }
                field("Item No."; "Item No.")
                {
                    ApplicationArea = All;
                }
                field(Description; Description)
                {
                    ApplicationArea = All;
                }
                field("Qty."; "Qty.")
                {
                    ApplicationArea = All;
                }
                field(Date; Date)
                {
                    ApplicationArea = All;
                }
                field(Time; Time)
                {
                    ApplicationArea = All;
                }
                field(Error; Error)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(navigation)
        {
            group("&Functions")
            {
                Caption = '&Functions';
                action("Create Item Journals")
                {
                    Caption = 'Create Item Journals';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        lcduProcess: Codeunit "QIX Handheld Processing";
                        BeltekTransfers: Record "QIX Beltek Transfers";
                    begin
                        //>> UPG2015_PRA Start
                        //Rec.MARKEDONLY(TRUE);
                        //lcduProcess.ProcessTransfers(Rec);
                        //Rec.CLEARMARKS;
                        //Rec.MARKEDONLY(FALSE);
                        CurrPage.SetSelectionFilter(BeltekTransfers);
                        lcduProcess.ProcessTransfers(BeltekTransfers);
                        //<< UPG2015_PRA End
                    end;
                }
            }
        }
    }
}

