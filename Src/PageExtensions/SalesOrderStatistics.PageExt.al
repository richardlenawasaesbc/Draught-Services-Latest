pageextension 50055 "QIX Sales Order Statistics" extends "Sales Order Statistics"
{
    // //CD  Calculate total less deposit amount
    //       Added new global TotalAmount3 + Code below
    //       Add deposit lines to the form
    // //CD37.02  Calcfields the Posted Deposits
    //            Added Variable TotalDeposits
    //            Changed first tab Deposits to TotalDeposits
    //            Added Code
    layout
    {
        addafter("TotalAmount2[1]")
        {
            field("QIX TotalDeposits"; TotalDeposits)
            {
                Caption = 'Total Deposit';
                Editable = false;
                ApplicationArea = All;
            }
            field("QIX TotalAmount3[1]"; TotalAmount3[1])
            {
                Caption = 'Total Due less Deposit';
                Editable = false;
                Style = Strong;
                StyleExpr = TRUE;
                ApplicationArea = All;
            }
        }
        addafter("TotalExclVAT_Invoicing")
        {
            field("QIX Deposit Amount Applied2"; "QIX Deposit Amount Applied")
            {
                Caption = 'Deposit Amount Applied';
                Editable = false;
                ApplicationArea = All;
            }
            field("QIX TotalAmount3[2]"; TotalAmount3[2])
            {
                Caption = 'Total Due less Deposit';
                Editable = false;
                Style = Strong;
                StyleExpr = TRUE;
                ApplicationArea = All;
            }
        }
        addafter("TotalAmount2[3]")
        {
            field("QIX Deposit Amount Applied3"; "QIX Deposit Amount Applied")
            {
                Caption = 'Deposit Amount Applied';
                Editable = false;
                ApplicationArea = All;
            }
            field("QIX TotalAmount3[3]"; TotalAmount3[3])
            {
                Caption = 'Total Due less Deposit';
                Editable = false;
                Style = Strong;
                StyleExpr = TRUE;
                ApplicationArea = All;
            }
        }
    }

    var
        TotalAmount3: array[3] of Decimal;
        TotalDeposits: Decimal;

    trigger OnAfterGetRecord()
    var
        i: Integer;
    begin
        FOR i := 1 TO 3 DO BEGIN
            //CD
            TotalAmount3[i] := TotalAmount2[i] + Rec."QIX Deposit Amount Applied";
            //CD37.02
            Rec.CalcFields("QIX Posted Deposits");
            if Rec."QIX Posted Deposits" <> 0 then
                TotalDeposits := Rec."QIX Posted Deposits"
            else
                TotalDeposits := Rec."QIX Deposit Amount Applied";

            TotalAmount3[1] := TotalAmount2[1] + TotalDeposits;
        end;
    end;
}

