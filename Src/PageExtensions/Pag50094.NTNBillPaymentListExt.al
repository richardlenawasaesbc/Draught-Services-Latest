pageextension 50094 "QIX NTN Bill Payment List" extends "NTN Bill Payment List"
{
    PromotedActionCategories = 'New,Process,Report,Nav-to-Net';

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
                PromotedCategory = Category4;
                PromotedIsBig = TRUE;
                PromotedOnly = TRUE;

                trigger OnAction()
                var
                    NTNBillPaymentHeader: Record "NTN Bill Payment Header";
                    QIXNTNBillPaymentCard: Report "QIX NTN Bill Payment Card";
                Begin
                    //NTNBillPaymentHeader := Rec;
                    //NTNBillPaymentHeader.SetRecFilter();
                    //CurrPage.SetSelectionFilter(NTNBillPaymentHeader);
                    NTNBillPaymentHeader.CopyFilters(Rec);

                    clear(QIXNTNBillPaymentCard);
                    QIXNTNBillPaymentCard.SetTraceLog(TRUE);
                    QIXNTNBillPaymentCard.SetShowErrors(FALSE);
                    QIXNTNBillPaymentCard.SetTableView(NTNBillPaymentHeader);
                    QIXNTNBillPaymentCard.RunModal();
                End;
            }

            action(PostedDeposit)
            {
                ApplicationArea = All;
                Caption = 'Posted Deposit';
                Image = CreditCard;
                Promoted = TRUE;
                PromotedCategory = Category4;
                PromotedIsBig = TRUE;
                PromotedOnly = TRUE;
                RunObject = Page "Posted Deposit List";
                RunPageLink = "No." = FIELD("QIX Posted Deposit No.");
            }
        }
    }
}