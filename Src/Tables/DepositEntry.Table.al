table 70000 "QIX Deposit Entry"
{
    // //CD37.02  Add a new key "Sales Order No." with SumIndex of: Amount,Remaining Amount
    // //CD37.03  Add a new key "Document No.","Customer No.","Sales Order No."
    // 
    // AXJST00006 - Prepaid Bank Deposits
    //   08/31/04 - Added new field Reference No., code 20
    // 
    // QIX01.01.01 21/05/2015 1CF_MBE Upgrade to NAV2015
    //                           480 "Dimension Set ID" field added for dimension functionality
    //                           ShowDimensions function added

    Caption = 'Deposit Entry';
    DrillDownPageID = "QIX Deposit Entry";
    LookupPageID = "QIX Deposit Entry";

    fields
    {
        field(1; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
        }
        field(5; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            Editable = false;
        }
        field(10; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
        }
        field(12; "Customer Posting Group"; Code[20])
        {
            Caption = 'Customer Posting Group';
            TableRelation = "Customer Posting Group";
        }
        field(13; "Deposit Account No."; Code[20])
        {
            Caption = 'Deposit Account No.';
            TableRelation = "G/L Account";
        }
        field(14; "Currency Code"; Code[10])
        {
            Caption = 'Currency Code';
            TableRelation = Currency;
        }
        field(15; Amount; Decimal)
        {
            Caption = 'Amount';
        }
        field(20; Closed; Boolean)
        {
            Caption = 'Closed';
        }
        field(23; "Shortcut Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,1,1';
            Caption = 'Shortcut Dimension 1 Code';
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No." = CONST(1));
        }
        field(24; "Shortcut Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,1,2';
            Caption = 'Shortcut Dimension 2 Code';
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No." = CONST(2));
        }
        field(25; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(30; "Remaining Amount"; Decimal)
        {
            Caption = 'Remaining Amount';
        }
        field(31; "Sales Order No."; Code[20])
        {
            Caption = 'Sales Order No.';
        }
        field(35; "QIX NTN Bill Payment No."; Code[20])
        {
            Caption = 'NTN Bill Payment No.';
        }
        field(50; "Deposit Amt. Applied"; Decimal)
        {
            CalcFormula = Sum("Sales Header"."QIX Deposit Amount Applied" WHERE("Document Type" = CONST(Order),
                                                                                 "QIX Deposit Entry No." = FIELD("Entry No.")));
            Caption = 'Deposit Amt. Applied';
            Description = 'Flow field';
            Editable = false;
            FieldClass = FlowField;
        }
        field(480; "Dimension Set ID"; Integer)
        {
            Caption = 'Dimension Set ID';
            Editable = false;
            TableRelation = "Dimension Set Entry";

            trigger OnLookup()
            begin
                ShowDimensions;
            end;
        }
        field(50000; "Reference No."; Code[35])
        {
            Caption = 'Reference No.';
            Description = 'AXJST00006';
        }
    }

    keys
    {
        key(Key1; "Entry No.")
        {
            Clustered = true;
            SumIndexFields = "Remaining Amount";
        }
        key(Key2; "Document No.", "Posting Date")
        {
        }
        key(Key3; "Customer No.", "Entry No.")
        {
        }
        key(Key4; "Customer No.", "Shortcut Dimension 1 Code", "Shortcut Dimension 2 Code", "Posting Date")
        {
            SumIndexFields = "Remaining Amount";
        }
        key(Key5; "Sales Order No.")
        {
            SumIndexFields = Amount, "Remaining Amount";
        }
        key(Key6; "Document No.", "Customer No.", "Sales Order No.")
        {
        }
    }

    fieldgroups
    {
    }

    var
        EditDepositCU: Codeunit "QIX Deposit Jnl.-Post Line";
        CurrentFieldNo: Integer;

    procedure ShowDimensions()
    var
        DimMgt: Codeunit DimensionManagement;
    begin
        DimMgt.ShowDimensionSet("Dimension Set ID", StrSubstNo('%1 %2', TableCaption, "Entry No."));
    end;
}

