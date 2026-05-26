page 70016 "QIX Integration Setup"
{
    Caption = 'Route Administator Integration Setup';
    PageType = Card;
    SourceTable = "QIX Integration Setup";
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                group(Control1000000002)
                {
                    ShowCaption = false;
                    field("Salesperson Mask"; "Salesperson Mask")
                    {
                        ApplicationArea = All;
                    }
                    field("Aged AR Date Calc."; "Aged AR Date Calc.")
                    {
                        ApplicationArea = All;
                    }
                    field("Remit-To Code"; "Remit-To Code")
                    {
                        ApplicationArea = All;
                    }
                    field("Item Jnl. Template"; "Item Jnl. Template")
                    {
                        ApplicationArea = All;
                    }
                    field("Item Jnl. Batch"; "Item Jnl. Batch")
                    {
                        ApplicationArea = All;
                    }
                    field("Internal Supplier Code"; "Internal Supplier Code")
                    {
                        ApplicationArea = All;
                    }
                    field("External Supplier Code"; "External Supplier Code")
                    {
                        ApplicationArea = All;
                    }
                    field("Main Warehouse"; "Main Warehouse")
                    {
                        ApplicationArea = All;
                    }
                    field("Use Route Admin. Taxes"; "Use Route Admin. Taxes")
                    {
                        ApplicationArea = All;
                    }
                    field("Signature File Path"; "Signature File Path")
                    {
                        ApplicationArea = All;
                    }
                }
            }
            group(Import)
            {
                Caption = 'Import';
                group(Control1000000004)
                {
                    ShowCaption = false;
                    field("Import Inventory Balance"; "Import Inventory Balance")
                    {
                        ApplicationArea = All;
                    }
                    field("Import Invoices"; "Import Invoices")
                    {
                        ApplicationArea = All;
                    }
                    field("Import Purchase Orders"; "Import Purchase Orders")
                    {
                        ApplicationArea = All;
                    }
                    field("Import Payments"; "Import Payments")
                    {
                        ApplicationArea = All;
                    }
                    field("Import Transfers"; "Import Transfers")
                    {
                        ApplicationArea = All;
                    }
                    field("Import GRNs"; "Import GRNs")
                    {
                        ApplicationArea = All;
                    }
                    field("Import Signatures"; "Import Signatures")
                    {
                        ApplicationArea = All;
                    }
                }
            }
            group(Export)
            {
                Caption = 'Export';
                field("Process Customer"; "Process Customer")
                {
                    ApplicationArea = All;
                }
                field("Process Customer Balance"; "Process Customer Balance")
                {
                    ApplicationArea = All;
                }
                field("Process Item"; "Process Item")
                {
                    ApplicationArea = All;
                }
                field("Process Aged AR"; "Process Aged AR")
                {
                    ApplicationArea = All;
                }
                field("Process Inventory Balance"; "Process Inventory Balance")
                {
                    ApplicationArea = All;
                }
                field("Process Pricing"; "Process Pricing")
                {
                    ApplicationArea = All;
                }
                field("Process AR Invoicing"; "Process AR Invoicing")
                {
                    ApplicationArea = All;
                }
                field("Process Invoices"; "Process Invoices")
                {
                    ApplicationArea = All;
                }
                field("Process Orders"; "Process Orders")
                {
                    ApplicationArea = All;
                }
                field("Process Purchase Orders"; "Process Purchase Orders")
                {
                    ApplicationArea = All;
                }
                field("Export Supplier Items"; "Export Supplier Items")
                {
                    ApplicationArea = All;
                }
                field("Process Load"; "Process Load")
                {
                    ApplicationArea = All;
                }
                field("Process Branches"; "Process Branches")
                {
                    ApplicationArea = All;
                }
            }
            group(Connection)
            {
                Caption = 'Connection';
                group(Control1000000006)
                {
                    ShowCaption = false;
                    field("Server Name"; "Server Name")
                    {
                        ApplicationArea = All;
                    }
                    field("Database Name"; "Database Name")
                    {
                        ApplicationArea = All;
                    }
                    field("User ID"; "User ID")
                    {
                        ApplicationArea = All;
                    }
                    field(Password; Password)
                    {
                        ExtendedDatatype = Masked;
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    actions
    {
    }

    var
        gblnProcessCustomer: Boolean;
        gblnProcessItem: Boolean;
        gblnProcessAgedAR: Boolean;
        gblnProcessItemBalance: Boolean;
}

