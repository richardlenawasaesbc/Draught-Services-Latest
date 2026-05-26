table 70029 "QIX Beltek Transfers"
{
    Caption = 'Beltek Transfers';
    DrillDownPageID = "QIX Beltek Transfer List";
    LookupPageID = "QIX Beltek Transfer List";

    fields
    {
        field(10; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
        }
        field(20; "Route No."; Code[30])
        {
            Caption = 'Route No.';
        }
        field(30; "From Location"; Code[20])
        {
            Caption = 'From Location';
        }
        field(40; "To Location"; Code[20])
        {
            Caption = 'To Location';
        }
        field(50; "Item No."; Code[20])
        {
            Caption = 'Item No.';
        }
        field(55; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(60; "Qty."; Decimal)
        {
            Caption = 'Qty.';
        }
        field(70; Date; Date)
        {
            Caption = 'Date';
        }
        field(80; Time; Time)
        {
            Caption = 'Time';
        }
        field(90; Error; Text[240])
        {
            Caption = 'Error';
        }
    }

    keys
    {
        key(Key1; "Entry No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

