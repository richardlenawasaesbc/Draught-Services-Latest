table 70028 "QIX Beltek Payments"
{
    Caption = 'Beltek Payments';
    DrillDownPageID = "QIX Beltek Payment List";
    LookupPageID = "QIX Beltek Payment List";

    fields
    {
        field(10; "Receipt No."; Code[20])
        {
            Caption = 'Receipt No.';
        }
        field(20; "Invoice No."; Code[30])
        {
            Caption = 'Invoice No.';
        }
        field(30; "Route No."; Code[20])
        {
            Caption = 'Route No.';
        }
        field(40; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
        }
        field(45; "Date Created"; Date)
        {
            Caption = 'Date Created';
        }
        field(50; "Cash Amount"; Decimal)
        {
            Caption = 'Cash Amount';
        }
        field(60; "Cheque Amount"; Decimal)
        {
            Caption = 'Cheque Amount';
        }
        field(70; "Cheque No."; Code[30])
        {
            Caption = 'Cheque No.';
        }
        field(80; "Debit Amount"; Decimal)
        {
            Caption = 'Debit Amount';
        }
        field(90; "Credit Card Amount"; Decimal)
        {
            Caption = 'Credit Card Amount';
        }
        field(100; Error; Text[250])
        {
            Caption = 'Error';
        }
    }

    keys
    {
        key(Key1; "Receipt No.", "Invoice No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

