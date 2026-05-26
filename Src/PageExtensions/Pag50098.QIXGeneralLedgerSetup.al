pageextension 50098 "QIX General Ledger Setup" extends "General Ledger Setup"
{
    layout
    {
        addlast(General)
        {
            field("Deposit Journal Template Name"; Rec."Deposit Journal Template Name")
            {
                ApplicationArea = All;
            }
            field("Deposit Journal Batch Name"; Rec."Deposit Journal Batch Name")
            {
                ApplicationArea = All;
            }
            field("Deposit Bal. Account Type"; Rec."Deposit Bal. Account Type")
            {
                ApplicationArea = All;
            }
            field("Deposit Bal. Account No."; Rec."Deposit Bal. Account No.")
            {
                ApplicationArea = All;
            }
        }
    }
}