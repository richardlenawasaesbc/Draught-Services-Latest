pageextension 50045 "QIX Sales Invoice Statistics" extends "Sales Invoice Statistics"
{
    // //CD  Add TotalAmount Variable
    //       Add one line of code
    //       Add Deposit to the form
    layout
    {
        addafter(AmountInclVAT)
        {
            field("QIX Deposit Amount Applied"; "QIX Deposit Amount Applied")
            {
                Caption = 'Deposit Amount Applied';
                ApplicationArea = All;
            }
            field("QIX TotalAmount"; TotalAmount)
            {
                Caption = 'Total Due Less Deposit';
                Style = Strong;
                StyleExpr = TRUE;
                ApplicationArea = All;
            }
        }
    }

    var
        TotalAmount: Decimal;


    trigger OnAfterGetRecord()
    var
        lSalesInvLine: Record "Sales Invoice Line";
    begin
        lSalesInvLine.SetCurrentKey("Document No.");
        lSalesInvLine.SetRange("Document No.", Rec."No.");
        lSalesInvLine.CalcSums("Amount Including VAT");
        TotalAmount := lSalesInvLine."Amount Including VAT" + Rec."QIX Deposit Amount Applied";
    end;
}

