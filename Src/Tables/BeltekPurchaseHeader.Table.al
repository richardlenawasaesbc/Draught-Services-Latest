table 70032 "QIX Beltek Purchase Header"
{
    Caption = 'Beltek Purchase Header';
    DrillDownPageID = "QIX Beltek Purchase Order List";
    LookupPageID = "QIX Beltek Purchase Order List";

    fields
    {
        field(10; "PO No."; Code[20])
        {
            Caption = 'PO No.';
        }
        field(20; Date; Date)
        {
            Caption = 'Date';
        }
        field(30; Time; Time)
        {
            Caption = 'Time';
        }
        field(40; "Route No."; Code[20])
        {
            Caption = 'Route No.';
        }
        field(50; "Warehouse No."; Code[20])
        {
            Caption = 'Warehouse No.';
        }
        field(60; "Supplier No."; Code[20])
        {
            Caption = 'Supplier No.';
        }
        field(70; "Supplier Reference No."; Code[20])
        {
            Caption = 'Supplier Reference No.';
        }
        field(80; Error; Text[240])
        {
            Caption = 'Error';
        }
    }

    keys
    {
        key(Key1; "PO No.")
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
        lrecBeltekPurchLine: Record "QIX Beltek Purchase Line";
    begin
        lrecBeltekPurchLine.SetRange("PO No.", "PO No.");
        if lrecBeltekPurchLine.Find('-') then
            lrecBeltekPurchLine.DeleteAll;
    end;
}

