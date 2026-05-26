table 70030 "QIX Beltek GRN Header"
{
    Caption = 'Beltek GRN Header';
    DrillDownPageID = "QIX Beltek GRN List";
    LookupPageID = "QIX Beltek GRN List";

    fields
    {
        field(10; "GRN No."; Code[20])
        {
            Caption = 'GRN No.';
        }
        field(20; "Purchase Order No."; Code[20])
        {
            Caption = 'Purchase Order No.';
        }
        field(30; "Order Date"; Date)
        {
            Caption = 'Order Date';
        }
        field(40; "Delivery Date"; Date)
        {
            Caption = 'Delivery Date';
        }
        field(50; "Route No."; Code[20])
        {
            Caption = 'Route No.';
        }
        field(60; "Warehouse No."; Code[20])
        {
            Caption = 'Warehouse No.';
        }
        field(70; "Supplier No."; Code[20])
        {
            Caption = 'Supplier No.';
        }
        field(80; "Supplier Reference No."; Code[20])
        {
            Caption = 'Supplier Reference No.';
        }
        field(90; "Reference No."; Code[20])
        {
            Caption = 'Reference No.';
        }
        field(100; Total; Decimal)
        {
            Caption = 'Total';
        }
        field(110; "Purchase Invoice No."; Code[20])
        {
            Caption = 'Purchase Invoice No.';
        }
        field(120; Error; Text[240])
        {
            Caption = 'Error';
        }
    }

    keys
    {
        key(Key1; "GRN No.")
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

    procedure DeleteLines()
    var
        lrecBeltekGRNLines: Record "QIX Beltek GRN Line";
    begin
        lrecBeltekGRNLines.SetRange("GRN No.", "GRN No.");
        if lrecBeltekGRNLines.Find('-') then
            lrecBeltekGRNLines.DeleteAll;
    end;
}

