tableextension 50052 "QIX General Ledger Setup" extends "General Ledger Setup"
{
    fields
    {
        field(50100; "Deposit Journal Template Name"; Code[10])
        {
            Caption = 'Deposit Journal Template Name';
            TableRelation = "Gen. Journal Template".Name where("Type" = Filter(Deposits));
        }
        field(50110; "Deposit Journal Batch Name"; Code[10])
        {
            Caption = 'Deposit Journal Batch Name';
            TableRelation = "Gen. Journal Batch".Name WHERE("Journal Template Name" = FIELD("Deposit Journal Template Name"));
        }
        field(50120; "Deposit Bal. Account Type"; Enum "Gen. Journal Account Type")
        {
            Caption = 'Deposit Bal. Account Type';
        }
        field(50130; "Deposit Bal. Account No."; Code[20])
        {
            Caption = 'Deposit Bal. Account No.';
            TableRelation = IF ("Deposit Bal. Account Type" = CONST("G/L Account")) "G/L Account"
            ELSE
            IF ("Deposit Bal. Account Type" = CONST(Customer)) Customer
            ELSE
            IF ("Deposit Bal. Account Type" = CONST(Vendor)) Vendor
            ELSE
            IF ("Deposit Bal. Account Type" = CONST("Bank Account")) "Bank Account"
            ELSE
            IF ("Deposit Bal. Account Type" = CONST("Fixed Asset")) "Fixed Asset"
            ELSE
            IF ("Deposit Bal. Account Type" = CONST(Employee)) Employee;
        }
    }
}