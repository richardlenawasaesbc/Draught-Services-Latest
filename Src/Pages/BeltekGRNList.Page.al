page 70030 "QIX Beltek GRN List"
{
    // UPG2015 2015-11-20 1CF_PRA Upgrade to NAV2015
    //                              Changed Code
    //                                <Action1102631029> - OnAction()

    Caption = 'Route Admin. Transfer Order Receipts';
    CardPageID = "QIX Beltek GRN Card";
    PageType = List;
    SourceTable = "QIX Beltek GRN Header";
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
                field("GRN No."; "GRN No.")
                {
                    ApplicationArea = All;
                }
                field("Purchase Order No."; "Purchase Order No.")
                {
                    ApplicationArea = All;
                }
                field("Order Date"; "Order Date")
                {
                    ApplicationArea = All;
                }
                field("Delivery Date"; "Delivery Date")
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
                field("Reference No."; "Reference No.")
                {
                    ApplicationArea = All;
                }
                field(Total; Total)
                {
                    ApplicationArea = All;
                }
                field("Purchase Invoice No."; "Purchase Invoice No.")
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
                    RunObject = Page "QIX Beltek GRN Card";
                    RunPageLink = "GRN No." = FIELD("GRN No.");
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
                        BeltekGRNHeader: Record "QIX Beltek GRN Header";
                    begin
                        //>> UPG2015_PRA Start
                        //Rec.MARKEDONLY(TRUE);
                        //lcduProcess.ProcessGRNs(Rec);
                        //Rec.CLEARMARKS;
                        //Rec.MARKEDONLY(FALSE);
                        CurrPage.SetSelectionFilter(BeltekGRNHeader);
                        lcduProcess.ProcessGRNs(BeltekGRNHeader);
                        //<< UPG2015_PRA End
                    end;
                }
            }
        }
    }
}

