pageextension 50092 "QIX NTN WebOrderDetailList Ext" extends "NTN Web Order Detail List"
{

    layout
    {
        addlast(Group)
        {
            field("Credit Card Pre-Auth Date"; Rec."Credit Card Pre-Auth Date")
            {
                ApplicationArea = All;
                Editable = false;
            }
            field("CC Pre-Auth Amount"; Rec."CC Pre-Auth Amount")
            {
                ApplicationArea = All;
                Editable = false;
            }
            field("QIX Card Charged"; Rec."QIX Card Charged")
            {
                ApplicationArea = All;
            }
            field("QIX Last Error Code"; Rec."QIX Last Error Code")
            {
                ApplicationArea = All;
            }
            field("QIX Last Error Text"; Rec."QIX Last Error Text")
            {
                ApplicationArea = All;
            }
            field("QIX Last Processing DateTime"; Rec."QIX Last Processing DateTime")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addfirst(Processing)
        {
            action(ChargeCards)
            {
                ApplicationArea = All;
                Caption = 'Charge Card';
                Image = CreditCard;
                Promoted = TRUE;
                PromotedCategory = Process;
                PromotedIsBig = TRUE;
                PromotedOnly = TRUE;

                trigger OnAction()
                var
                    NTNWebOrderDetail: Record "NTN Web Order Detail";
                    QIXSalesOrderChargeCard: Report "QIX Sales Order Charge Card";
                Begin
                    NTNWebOrderDetail.CopyFilters(Rec);

                    Clear(QIXSalesOrderChargeCard);
                    QIXSalesOrderChargeCard.SetTraceLog(TRUE);
                    QIXSalesOrderChargeCard.SetShowErrors(FALSE);
                    QIXSalesOrderChargeCard.SetTableView(NTNWebOrderDetail);
                    QIXSalesOrderChargeCard.RunModal();
                End;
            }
        }
    }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SETRANGE("QIX Card Charged", false);
        Rec.FilterGroup(0);
    end;
}