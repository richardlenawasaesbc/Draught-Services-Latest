page 70031 "QIX Beltek Purchase Order List"
{
    // UPG2015 2015-11-20 1CF_PRA Upgrade to NAV2015
    //                              Changed Code
    //                                <Action1102631020> - OnAction()

    Caption = 'Route Admin. Transfer Order Request';
    CardPageID = "QIX Beltek Transfer Order Card";
    PageType = List;
    SourceTable = "QIX Beltek Purchase Header";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                Editable = false;
                ShowCaption = false;
                field("PO No."; "PO No.")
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
                field("Route No."; "Route No.")
                {
                    ApplicationArea = All;
                }
                field("Warehouse No."; "Warehouse No.")
                {
                    ApplicationArea = All;
                }
                field("Supplier No."; "Supplier No.")
                {
                    ApplicationArea = All;
                }
                field("Supplier Reference No."; "Supplier Reference No.")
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
            group("&Tr. Order")
            {
                Caption = '&Tr. Order';
                action("&Card")
                {
                    Caption = '&Card';
                    RunObject = Page "QIX Beltek Transfer Order Card";
                    RunPageLink = "PO No." = FIELD("PO No.");
                    ShortCutKey = 'Shift+F5';
                    ApplicationArea = All;
                }
            }
            group("&Functions")
            {
                Caption = '&Functions';
                action("Process Lines")
                {
                    Caption = 'Process Lines';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        lcduProcess: Codeunit "QIX Handheld Processing";
                        BeltekPurchaseHeader: Record "QIX Beltek Purchase Header";
                    begin
                        //>> UPG2015_PRA Start
                        //Rec.MARKEDONLY(TRUE);
                        //lcduProcess.ProcessPurchOrders(Rec);
                        //Rec.CLEARMARKS;
                        //Rec.MARKEDONLY(FALSE);
                        CurrPage.SetSelectionFilter(BeltekPurchaseHeader);
                        lcduProcess.ProcessPurchOrders(BeltekPurchaseHeader);
                        //<< UPG2015_PRA End
                    end;
                }
            }
        }
    }
}

