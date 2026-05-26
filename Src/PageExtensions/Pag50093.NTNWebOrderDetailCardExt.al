pageextension 50093 "QIX NTN WebOrderDetailCard Ext" extends "NTN Web Order Detail Card"
{
    layout
    {
        addlast("General")
        {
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
                MultiLine = TRUE;
            }
            field("QIX Last Processing DateTime"; Rec."QIX Last Processing DateTime")
            {
                ApplicationArea = All;
            }
        }
        addlast(" Payment")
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
            field("CC Transaction Reference No."; Rec."CC Transaction Reference No.")
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
        addlast(content)
        {
            group("QIX Response")
            {
                Caption = 'Response';
                field("QIX Pmt CC Authorization Code"; Rec."QIX Pmt CC Authorization Code")
                {
                    ApplicationArea = All;
                }
                field("QIX Pmt CC Response Code"; Rec."QIX Pmt CC Response Code")
                {
                    ApplicationArea = All;
                }
                field("QIX Pmt CC Response Message"; Rec."QIX Pmt CC Response Message")
                {
                    ApplicationArea = All;
                }
                field("QIX Pmt CC Transaction ID"; Rec."QIX Pmt CC Transaction ID")
                {
                    ApplicationArea = All;
                }
                field("QIX Pmt CC Trans Reference No."; Rec."QIX Pmt CC Trans Reference No.")
                {
                    ApplicationArea = All;
                }
                field("QIX CC Payment Amount"; Rec."QIX CC Payment Amount")
                {
                    ApplicationArea = All;
                }
                field("QIX Payment DateTime"; Rec."QIX Payment DateTime")
                {
                    ApplicationArea = All;
                }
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
                    //NTNWebOrderDetail.CopyFilters(Rec);
                    NTNWebOrderDetail := Rec;
                    NTNWebOrderDetail.SetRecFilter();

                    Clear(QIXSalesOrderChargeCard);
                    QIXSalesOrderChargeCard.SetTraceLog(TRUE);
                    QIXSalesOrderChargeCard.SetShowErrors(TRUE);
                    QIXSalesOrderChargeCard.SetTableView(NTNWebOrderDetail);
                    QIXSalesOrderChargeCard.RunModal();
                End;
            }
            action(UpdatInfo)
            {
                ApplicationArea = All;
                Caption = 'Update Info';
                Image = UpdateUnitCost;
                Visible = FALSE;

                trigger OnAction()
                var
                    UpdateNTNWebOrderDetails: page "Update NTN Web Order Details";
                    NTNWebOrderDetail: Record "NTN Web Order Detail";
                begin
                    NTNWebOrderDetail := Rec;
                    NTNWebOrderDetail.SetRecFilter();

                    CLEAr(UpdateNTNWebOrderDetails);
                    UpdateNTNWebOrderDetails.SetTableView(NTNWebOrderDetail);
                    UpdateNTNWebOrderDetails.Run();
                    CurrPage.Update(FALSE);
                end;
            }
            action(CreateSalesOrder)
            {
                ApplicationArea = All;
                Caption = 'Create Sales Order';
                Image = SalesInvoice;
                Visible = FALSE;

                trigger OnAction()
                var
                    SalesHeader: Record "Sales Header";
                begin
                    SalesHeader.INIT;
                    SalesHeader."Document Type" := SalesHeader."Document Type"::Order;
                    SalesHeader."No." := Rec."No.";
                    SalesHeader.Insert(TRUE);

                    SalesHeader.Validate("Sell-to Customer No.", Rec."Web Customer No.");
                    SalesHeader.Modify();
                    CurrPage.Update(FALSE);
                end;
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