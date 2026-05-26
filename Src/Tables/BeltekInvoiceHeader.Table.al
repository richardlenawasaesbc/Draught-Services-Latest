table 70025 "QIX Beltek Invoice Header"
{
    Caption = 'Beltek Invoice Header';
    DrillDownPageID = "QIX Beltek Invoice List";
    LookupPageID = "QIX Beltek Invoice List";

    fields
    {
        field(20; "Invoice No."; Code[20])
        {
            Caption = 'Invoice No.';
        }
        field(30; "Order No."; Code[20])
        {
            Caption = 'Order No.';
        }
        field(40; "PO Number"; Code[30])
        {
            Caption = 'PO Number';
        }
        field(50; "Warehouse No."; Code[10])
        {
            Caption = 'Warehouse No.';
        }
        field(60; "Route No."; Code[10])
        {
            Caption = 'Route No.';
        }
        field(70; "Customer No."; Code[10])
        {
            Caption = 'Customer No.';

            trigger OnValidate()
            begin
                CalcFields("Customer Name");
            end;
        }
        field(75; "Customer Name"; Text[100])
        {
            CalcFormula = Lookup(Customer.Name WHERE("Search Name" = FIELD("Customer No.")));
            Caption = 'Customer Name';
            Editable = false;
            FieldClass = FlowField;
        }
        field(80; "Sales Rep. No."; Code[30])
        {
            Caption = 'Sales Rep. No.';
        }
        field(90; "Invoice Total"; Decimal)
        {
            Caption = 'Invoice Total';
        }
        field(100; Sales; Decimal)
        {
            Caption = 'Sales';
        }
        field(110; "Cash Amount"; Decimal)
        {
            Caption = 'Cash Amount';
        }
        field(120; "Check Amount"; Decimal)
        {
            Caption = 'Check Amount';
        }
        field(130; "Check Number"; Integer)
        {
            Caption = 'Check Number';
        }
        field(140; "Charge Amount"; Decimal)
        {
            Caption = 'Charge Amount';
        }
        field(150; "Debit Amount"; Decimal)
        {
            Caption = 'Debit Amount';
        }
        field(160; "CC Amount"; Decimal)
        {
            Caption = 'CC Amount';
        }
        field(170; "Date Created"; Date)
        {
            Caption = 'Date Created';
        }
        field(175; "Time Created"; Time)
        {
            Caption = 'Time Created';
        }
        field(180; "Created By"; Code[30])
        {
            Caption = 'Created By';
        }
        field(185; "Tax Group No."; Integer)
        {
            Caption = 'Tax Group No.';
        }
        field(190; Error; Text[250])
        {
            Caption = 'Error';
        }
        field(200; Invoice; Boolean)
        {
            Caption = 'Invoice';
        }
    }

    keys
    {
        key(Key1; "Invoice No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnDelete()
    begin
        DeleteLines;
    end;

    var
        lrecBeltekInvoiceLines: Record "QIX Beltek Invoice Line";

    procedure DeleteLines()
    begin
        lrecBeltekInvoiceLines.SetRange("Invoice No", "Invoice No.");
        if lrecBeltekInvoiceLines.Find('-') then
            lrecBeltekInvoiceLines.DeleteAll;
    end;
}

