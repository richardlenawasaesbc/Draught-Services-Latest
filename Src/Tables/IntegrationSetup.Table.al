table 70015 "QIX Integration Setup"
{
    Caption = 'Route Administrator Integration Setup';
    // DrillDownPageID = 50004;
    // LookupPageID = 50004;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(10; "Server Name"; Text[30])
        {
            Caption = 'Server Name';
        }
        field(20; "Database Name"; Text[30])
        {
            Caption = 'Database Name';
        }
        field(30; "User ID"; Text[30])
        {
            Caption = 'User ID';
        }
        field(40; Password; Text[30])
        {
            Caption = 'Password';
        }
        field(50; "Salesperson Mask"; Integer)
        {
            Caption = 'Salesperson Mask';
        }
        field(60; "Remit-to"; Integer)
        {
            Caption = 'Remit-to';
        }
        field(70; "Process Customer"; Boolean)
        {
            Caption = 'Process Customer';
        }
        field(80; "Process Item"; Boolean)
        {
            Caption = 'Process Item';
        }
        field(90; "Process Aged AR"; Boolean)
        {
            Caption = 'Process Aged AR';
        }
        field(100; "Process Inventory Balance"; Boolean)
        {
            Caption = 'Process Inventory Balance';
        }
        field(110; "Aged AR Date Calc."; DateFormula)
        {
            Caption = 'Aged AR Date Calc.';
        }
        field(120; "Remit-To Code"; Code[3])
        {
            Caption = 'Remit-To Code';
        }
        field(130; "Process Pricing"; Boolean)
        {
            Caption = 'Process Pricing';
        }
        field(140; "Process AR Invoicing"; Boolean)
        {
            Caption = 'Process AR Invoicing';
        }
        field(150; "Process Invoices"; Boolean)
        {
            Caption = 'Process Invoices';
        }
        field(160; "Process Orders"; Boolean)
        {
            Caption = 'Process Orders';
        }
        field(170; "Process Purchase Orders"; Boolean)
        {
            Caption = 'Process Purchase Orders';
        }
        field(171; "Import Inventory Balance"; Boolean)
        {
            Caption = 'Import Inventory Balance';
        }
        field(172; "Import Invoices"; Boolean)
        {
            Caption = 'Import Invoices';
        }
        field(173; "Import Purchase Orders"; Boolean)
        {
            Caption = 'Import Purchase Orders';
        }
        field(174; "Import Payments"; Boolean)
        {
            Caption = 'Import Payments';
        }
        field(175; "Import Transfers"; Boolean)
        {
            Caption = 'Import Transfers';
        }
        field(176; "Import GRNs"; Boolean)
        {
            Caption = 'Import GRNs';
        }
        field(180; "Item Jnl. Template"; Code[20])
        {
            Caption = 'Item Jnl. Template';
            TableRelation = "Item Journal Template".Name;
        }
        field(190; "Item Jnl. Batch"; Code[20])
        {
            Caption = 'Item Jnl. Batch';
            TableRelation = "Item Journal Batch".Name WHERE("Journal Template Name" = FIELD("Item Jnl. Template"));
        }
        field(200; "Internal Supplier Code"; Code[10])
        {
            Caption = 'Internal Supplier Code';
        }
        field(210; "External Supplier Code"; Code[20])
        {
            Caption = 'External Supplier Code';
        }
        field(220; "Export Supplier Items"; Boolean)
        {
            Caption = 'Export Supplier Items';
        }
        field(230; "Main Warehouse"; Code[20])
        {
            Caption = 'Main Warehouse';
            TableRelation = Location;
        }
        field(240; "Process Load"; Boolean)
        {
            Caption = 'Process Load';
        }
        field(250; "Process Branches"; Boolean)
        {
            Caption = 'Process Branches';
        }
        field(260; "Import Signatures"; Boolean)
        {
            Caption = 'Import Signatures';
        }
        field(270; "Process Customer Balance"; Boolean)
        {
            Caption = 'Process Customer Balance';
        }
        field(280; "Signature File Path"; Text[200])
        {
            Caption = 'Signature File Path';
        }
        field(290; "Use Route Admin. Taxes"; Boolean)
        {
            Caption = 'Use Route Admin. Taxes';
        }
    }

    keys
    {
        key(Key1; "Primary Key")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

