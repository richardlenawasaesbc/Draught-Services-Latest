page 70024 "QIX Beltek Invoice List"
{
    // UPG2015 2015-11-20 1CF_PRA Upgrade to NAV2015
    //                              Changed Code
    //                                <Action1102631024> - OnAction()
    //                                <Action1102631017> - OnAction()

    Caption = 'Route Admin. Invoice List';
    CardPageID = "QIX Beltek Sales Invoice";
    Editable = false;
    PageType = List;
    SourceTable = "QIX Beltek Invoice Header";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                ShowCaption = false;
                field(Invoice; Invoice)
                {
                    ApplicationArea = All;
                }
                field("Invoice No."; "Invoice No.")
                {
                    ApplicationArea = All;
                }
                field("Route No."; "Route No.")
                {
                    ApplicationArea = All;
                }
                field("Tax Group No."; "Tax Group No.")
                {
                    ApplicationArea = All;
                }
                field("Date Created"; "Date Created")
                {
                    ApplicationArea = All;
                }
                field("Time Created"; "Time Created")
                {
                    ApplicationArea = All;
                }
                field("Customer No."; "Customer No.")
                {
                    ApplicationArea = All;
                }
                field("CC Amount"; "CC Amount")
                {
                    ApplicationArea = All;
                }
                field("Customer Name"; "Customer Name")
                {
                    ApplicationArea = All;
                }
                field("Invoice Total"; "Invoice Total")
                {
                    ApplicationArea = All;
                }
                field("Charge Amount"; "Charge Amount")
                {
                    ApplicationArea = All;
                }
                field("Cash Amount"; "Cash Amount")
                {
                    ApplicationArea = All;
                }
                field("Check Amount"; "Check Amount")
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
                action("Check Invoice(s)")
                {
                    Caption = 'Check Invoice(s)';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        lcduProcess: Codeunit "QIX Handheld Processing";
                        BeltekInvoiceHeader: Record "QIX Beltek Invoice Header";
                    begin
                        //>> UPG2015_PRA Start
                        //Rec.MARKEDONLY(TRUE);
                        //lcduProcess.CheckInvoices(Rec);
                        //Rec.CLEARMARKS;
                        //Rec.MARKEDONLY(FALSE);
                        CurrPage.SetSelectionFilter(BeltekInvoiceHeader);
                        lcduProcess.CheckInvoices(BeltekInvoiceHeader);
                        //<< UPG2015_PRA End
                    end;
                }
                action("Create Invoice(s)")
                {
                    Caption = 'Create Invoice(s)';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        lcduProcess: Codeunit "QIX Handheld Processing";
                        BeltekInvoiceHeader: Record "QIX Beltek Invoice Header";
                    begin
                        //>> UPG2015_PRA Start
                        //Rec.MARKEDONLY(TRUE);
                        //lcduProcess.ProcessInvoices(Rec);
                        //Rec.CLEARMARKS;
                        //Rec.MARKEDONLY(FALSE);
                        CurrPage.SetSelectionFilter(BeltekInvoiceHeader);
                        lcduProcess.ProcessInvoices(BeltekInvoiceHeader);
                        //<< UPG2015_PRA End
                    end;
                }
            }
        }
    }
}

