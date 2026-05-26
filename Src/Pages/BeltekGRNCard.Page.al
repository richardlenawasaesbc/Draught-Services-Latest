page 70037 "QIX Beltek GRN Card"
{
    Caption = 'Route Admin. GRN Card';
    PageType = Document;
    SourceTable = "QIX Beltek GRN Header";

    layout
    {
        area(content)
        {
            group(Control1)
            {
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
            }
            part(Control1102631000; "QIX Beltek GRN Line Subform")
            {
                SubPageLink = "GRN No." = FIELD("GRN No.");
                ApplicationArea = All;
            }
        }
    }

    actions
    {
    }
}

