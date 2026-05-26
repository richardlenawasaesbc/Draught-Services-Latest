pageextension 50099 "QIX NTN Bill Payment Card" extends "NTN Bill Payment Card"
{
    layout
    {
        addlast("<General>")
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
                field("QIX Payment DateTime"; Rec."QIX Payment DateTime")
                {
                    ApplicationArea = All;
                }
                field("QIX Deposit No."; Rec."QIX Deposit No.")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        DepositHeader: Record "Deposit Header";
                        DepositPage: Page Deposit;
                    begin
                        Rec.Testfield("QIX Deposit No.");
                        DepositHeader.GET(Rec."QIX Deposit No.");

                        clear(DepositPage);
                        DepositPage.SetRecord(DepositHeader);
                        DepositPage.RunModal();
                    end;
                }
                field("QIX Posted Deposit"; Rec."QIX Posted Deposit")
                {
                    ApplicationArea = All;
                }
                field("QIX Posted Deposit No."; Rec."QIX Posted Deposit No.")
                {
                    ApplicationArea = All;
                    Editable = false;

                    trigger OnDrillDown()
                    var
                        PostedDepositHeadeR: Record "Posted Deposit Header";
                        PostedDeposit: Page "Posted Deposit";
                    begin
                        Rec.Testfield("QIX Posted Deposit No.");
                        PostedDepositHeadeR.GET(Rec."QIX Posted Deposit No.");
                        clear(PostedDeposit);
                        PostedDeposit.SetRecord(PostedDepositHeader);
                        PostedDeposit.RunModal();
                    end;
                }
                field("QIX Deposit Amount"; Rec."QIX Deposit Amount")
                {
                    ApplicationArea = All;
                }
                field("QIX Deposit Entry"; Rec."QIX Deposit Entry")
                {
                    ApplicationArea = All;
                }
                field("QIX Deposit Jnl Line No."; Rec."QIX Deposit Jnl Line No.")
                {
                    ApplicationArea = All;
                    Visible = false;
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
                    NTNBillPaymentHeader: Record "NTN Bill Payment Header";
                    QIXNTNBillPaymentCard: Report "QIX NTN Bill Payment Card";
                Begin
                    NTNBillPaymentHeader := Rec;
                    NTNBillPaymentHeader.SetRecFilter();

                    clear(QIXNTNBillPaymentCard);
                    QIXNTNBillPaymentCard.SetTraceLog(TRUE);
                    QIXNTNBillPaymentCard.SetShowErrors(TRUE);
                    QIXNTNBillPaymentCard.SetTableView(NTNBillPaymentHeader);
                    QIXNTNBillPaymentCard.RunModal();
                End;
            }
        }
        addfirst(Processing)
        {
            action(PostedDeposit)
            {
                ApplicationArea = All;
                Caption = 'Posted Deposit';
                Image = CreditCard;
                Promoted = TRUE;
                PromotedCategory = Process;
                PromotedIsBig = TRUE;
                PromotedOnly = TRUE;
                RunObject = Page "Posted Deposit List";
                RunPageLink = "No." = FIELD("QIX Posted Deposit No.");
            }
        }
    }
}