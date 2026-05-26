page 70026 "QIX Beltek Sales Invoice"
{
    Caption = 'Route Admin. Sales Invoice';
    InsertAllowed = false;
    PageType = Document;
    RefreshOnActivate = true;
    SourceTable = "QIX Beltek Invoice Header";
    SourceTableView = SORTING("Invoice No.");

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                field("Invoice No."; "Invoice No.")
                {
                    ApplicationArea = All;
                }
                field("Warehouse No."; "Warehouse No.")
                {
                    ApplicationArea = All;
                }
                field("Route No."; "Route No.")
                {
                    ApplicationArea = All;
                }
                field("Customer No."; "Customer No.")
                {
                    ApplicationArea = All;
                }
                field("Customer Name"; "Customer Name")
                {
                    DrillDown = false;
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Date Created"; "Date Created")
                {
                    ApplicationArea = All;
                }
                field("Sales Rep. No."; "Sales Rep. No.")
                {
                    ApplicationArea = All;
                }
                field("Invoice Total"; "Invoice Total")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Charge Amount"; "Charge Amount")
                {
                    ApplicationArea = All;
                }
                field("Debit Amount"; "Debit Amount")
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
                field("Tax Group No."; "Tax Group No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Control1102631001; "QIX Beltek Invoice Subform")
            {
                SubPageLink = "Invoice No" = FIELD("Invoice No.");
                ApplicationArea = All;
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
                action("Create Invoice")
                {
                    Caption = 'Create Invoice';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        lcduProcess: Codeunit "QIX Handheld Processing";
                    begin
                        Rec.SetRecFilter;
                        lcduProcess.ProcessInvoices(Rec);
                        Clear(Rec);
                    end;
                }
            }
        }
    }
}

