page 70033 "QIX Beltek Registers"
{
    Caption = 'Route Admin. Registers';
    Editable = false;
    PageType = List;
    SourceTable = "QIX Beltek Register";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                ShowCaption = false;
                field("No."; "No.")
                {
                    ApplicationArea = All;
                }
                field(Type; Type)
                {
                    ApplicationArea = All;
                }
                field("From Doc. No."; "From Doc. No.")
                {
                    ApplicationArea = All;
                }
                field("To Doc. No."; "To Doc. No.")
                {
                    ApplicationArea = All;
                }
                field("Creation Date"; "Creation Date")
                {
                    ApplicationArea = All;
                }
                field("User ID"; "User ID")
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
            group("&Register")
            {
                Caption = '&Register';
                action(Invoices)
                {
                    Caption = 'Invoices';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        lrecSalesHeader: Record "Sales Header";
                    begin
                        lrecSalesHeader.SetCurrentKey("Document Type", "No.");
                        lrecSalesHeader.SetRange("Document Type", lrecSalesHeader."Document Type"::Invoice);
                        lrecSalesHeader.SetRange("No.", "From Doc. No.", "To Doc. No.");
                        PAGE.Run(PAGE::"Sales List", lrecSalesHeader);
                    end;
                }
                action(Orders)
                {
                    Caption = 'Orders';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        lrecSalesHeader: Record "Sales Header";
                    begin
                        lrecSalesHeader.SetCurrentKey("Document Type", "No.");
                        lrecSalesHeader.SetRange("Document Type", lrecSalesHeader."Document Type"::Order);
                        lrecSalesHeader.SetRange("No.", "From Doc. No.", "To Doc. No.");
                        PAGE.Run(PAGE::"Sales List", lrecSalesHeader);
                    end;
                }
                action("Transfer Orders")
                {
                    Caption = 'Transfer Orders';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        lrecTransferHeader: Record "Transfer Header";
                    begin
                        lrecTransferHeader.SetCurrentKey("No.");
                        lrecTransferHeader.SetRange("No.", "From Doc. No.", "To Doc. No.");
                        PAGE.Run(PAGE::"Transfer Orders", lrecTransferHeader);
                    end;
                }
            }
        }
    }
}

