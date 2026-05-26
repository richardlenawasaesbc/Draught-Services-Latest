table 70003 "QIX Deposit Setup"
{
    Caption = 'Deposit Setup';

    fields
    {
        field(1; "Entry No"; Code[2])
        {
            Caption = 'Entry No';
        }
        field(2; "Journal Template Name"; Code[10])
        {
            Caption = 'Journal Template Name';
            TableRelation = "Gen. Journal Template";
        }
        field(3; "Journal Batch Name"; Code[10])
        {
            Caption = 'Journal Batch Name';
        }
        field(5; "Bal. Account Type"; Enum "Gen. Journal Account Type")
        {
            Caption = 'Bal. Account Type';
        }
        field(6; "Bal. Account No."; Code[20])
        {
            Caption = 'Bal. Account No.';
            TableRelation = IF ("Bal. Account Type" = CONST("G/L Account")) "G/L Account"
            ELSE
            IF ("Bal. Account Type" = CONST(Customer)) Customer
            ELSE
            IF ("Bal. Account Type" = CONST(Vendor)) Vendor
            ELSE
            IF ("Bal. Account Type" = CONST("Bank Account")) "Bank Account"
            ELSE
            IF ("Bal. Account Type" = CONST("Fixed Asset")) "Fixed Asset"
            ELSE
            IF ("Bal. Account Type" = CONST(Employee)) Employee;
        }
        field(10; "Source Code"; Code[10])
        {
            Caption = 'Source Code';
            Editable = true;
            TableRelation = "Source Code";
        }
        field(20; "Ledger Application Source Code"; Code[10])
        {
            Caption = 'Ledger Application Source Code';
            TableRelation = "Source Code";
        }
        field(30; "Auto Attach First Deposit"; Boolean)
        {
            Caption = 'Auto Attach First Deposit';
            Description = 'CD37.02';
        }
    }

    keys
    {
        key(Key1; "Entry No")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

