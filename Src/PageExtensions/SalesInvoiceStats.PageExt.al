pageextension 50046 "QIX Sales Invoice Stats." extends "Sales Invoice Stats."
{
    // //CD  Add TotalAmount Variable
    //       Add one line of code
    //       Add deposit line to form
    layout
    {
        addafter(AmountInclTax)
        {
            field("QIX Deposit Amount Applied"; "QIX Deposit Amount Applied")
            {
                Caption = 'Deposit Amount Applied';
                ApplicationArea = All;
            }
            field("QIX TotalAmount"; TotalAmount)
            {
                Caption = 'Total Due less Deposit';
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

