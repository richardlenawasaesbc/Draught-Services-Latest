page 50096 "QIX Posted NTN Bill Pmt Card"
{
    // version DVPW18.33.00

    // DVPLW20151116 Added "CC Subcharge"
    // DVPLW20160919 - Added new field "Pre-Auth Amount"
    // DVPAM20170407 - Email field added to bill payment online card and Masking of the credit card field
    // DVPAM20170425 - Added the Web Transaction No to the form and Adding Company name for Bill Payment online
    // DVPAM20170712 - CC Pass Phrase and Salt value field were missing data. Fixed it.
    // DVPAM20170913 - Added Web Holding Add. Info Tab

    Caption = 'Posted NTN Bill Payment Card';
    PageType = Card;
    Editable = false;
    ModifyAllowed = false;
    InsertAllowed = FALSE;
    DeleteAllowed = false;
    SourceTable = "NTN Bill Payment Header";
    SourceTableView = WHERE("QIX Card Charged" = FILTER(TRUE));

    layout
    {
        area(content)
        {
            group("<General>")
            {
                Caption = 'General';
                field("No."; "No.")
                {
                    ToolTip = 'No.';
                    ApplicationArea = All;
                }
                field(Website; Website)
                {
                    ToolTip = 'Website';
                    ApplicationArea = All;
                }
                field("Currency Code"; "Currency Code")
                {
                    ToolTip = 'Currency Code';
                    ApplicationArea = All;
                }
                field("Customer No."; "Customer No.")
                {
                    ToolTip = 'Customer No.';
                    ApplicationArea = All;
                }
                field("Nav Contact No"; "Nav Contact No")
                {
                    ToolTip = 'Nav Contact No';
                    ApplicationArea = All;
                }
                field("Shopper Id"; "Shopper Id")
                {
                    ToolTip = 'Shopper Id';
                    Caption = 'Shopper Id';
                    ApplicationArea = All;
                }
                field(Amount; Amount)
                {
                    ToolTip = 'Amount';
                    ApplicationArea = All;
                }
                field("Payment Date"; "Payment Date")
                {
                    ToolTip = 'Payment Date';
                    ApplicationArea = All;
                }
                field("Payment Time"; "Payment Time")
                {
                    ToolTip = 'Payment Time';
                    ApplicationArea = All;
                }
                field("Resent Bill Payment"; "Resent Bill Payment")
                {
                    ToolTip = 'Resent Bill Payment';
                    ApplicationArea = All;
                }
                field("Resent Date"; "Resent Date")
                {
                    ToolTip = 'Resent Date';
                    ApplicationArea = All;
                }
                field("Resent Time"; "Resent Time")
                {
                    ToolTip = 'Resent Time';
                    ApplicationArea = All;
                }
                field(Comment; Comment)
                {
                    ToolTip = 'Comment';
                    ApplicationArea = All;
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
                    MultiLine = TRUE;
                }
                field("QIX Last Processing DateTime"; Rec."QIX Last Processing DateTime")
                {
                    ApplicationArea = All;
                }
            }
            group("<Payment>")
            {
                Caption = 'Payment';
                field("Credit Card Holder Name"; "Credit Card Holder Name")
                {
                    ToolTip = 'Credit Card Holder Name';
                    ApplicationArea = All;
                }
                field(ccno; ccno)
                {
                    ToolTip = 'ccno';
                    Caption = 'Credit Card No.';
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Credit Card Type"; "Credit Card Type")
                {
                    ToolTip = 'Credit Card Type';
                    ApplicationArea = All;
                }
                field("Credit Card Expiry Month"; "Credit Card Expiry Month")
                {
                    ToolTip = 'Credit Card Expiry Month';
                    ApplicationArea = All;
                }
                field("Credit Card Expiry Year"; "Credit Card Expiry Year")
                {
                    ToolTip = 'Credit Card Expiry Year';
                    ApplicationArea = All;
                }
                field("Web Transaction No."; "Web Transaction No.")
                {
                    ToolTip = 'Web Transaction No.';
                    ApplicationArea = All;
                }
                field("CC Authorization Code"; "CC Authorization Code")
                {
                    ToolTip = 'CC Authorization Code';
                    ApplicationArea = All;
                }
                field("CC Response Code"; "CC Response Code")
                {
                    ToolTip = 'CC Response Code';
                    ApplicationArea = All;
                }
                field("CC Response Message"; "CC Response Message")
                {
                    ToolTip = 'CC Response Message';
                    ApplicationArea = All;
                }
                field("CC Transaction ID"; "CC Transaction ID")
                {
                    ToolTip = 'CC Transaction ID';
                    ApplicationArea = All;
                }
                field("CC Transaction Reference No."; "CC Transaction Reference No.")
                {
                    ToolTip = 'CC Transaction Reference No.';
                    ApplicationArea = All;
                }
                field("CC Pass Phase"; "CC Pass Phase")
                {
                    ToolTip = 'CC Pass Phase';
                    Editable = false;
                    HideValue = false;
                    ApplicationArea = All;
                }
                field("CC Pass Salts"; "CC Pass Salts")
                {
                    ToolTip = 'CC Pass Salts';
                    Editable = false;
                    HideValue = false;
                    ApplicationArea = All;
                }
                field("CC Subcharge"; "CC Subcharge")
                {
                    ToolTip = 'CC Subcharge';
                    ApplicationArea = All;
                }
                field("Pre-Auth Amount"; "Pre-Auth Amount")
                {
                    ToolTip = 'Pre-Auth Amount';
                    ApplicationArea = All;
                }
                field("Company Name"; "Company Name")
                {
                    ToolTip = 'Company Name';
                    ApplicationArea = All;
                }
                field("Bill-to Name"; "Bill-to Name")
                {
                    ToolTip = 'Bill-to Name';
                    ApplicationArea = All;
                }
                field("Bill-to Name 2"; "Bill-to Name 2")
                {
                    ToolTip = 'Bill-to Name 2';
                    ApplicationArea = All;
                }
                field("Bill-to Contact"; "Bill-to Contact")
                {
                    ToolTip = 'Bill-to Contact';
                    ApplicationArea = All;
                }
                field("Bill-to Address"; "Bill-to Address")
                {
                    ToolTip = 'Bill-to Address';
                    ApplicationArea = All;
                }
                field("Bill-to Address 2"; "Bill-to Address 2")
                {
                    ToolTip = 'Bill-to Address 2';
                    ApplicationArea = All;
                }
                field("Bill-to City"; "Bill-to City")
                {
                    ToolTip = 'Bill-to City';
                    ApplicationArea = All;
                }
                field("Bill-to Country Code"; "Bill-to Country Code")
                {
                    ToolTip = 'Bill-to Country Code';
                    ApplicationArea = All;
                }
                field("Bill-to Zip Code"; "Bill-to Zip Code")
                {
                    ToolTip = 'Bill-to Zip Code';
                    ApplicationArea = All;
                }
                field("Bill-to Phone No."; "Bill-to Phone No.")
                {
                    ToolTip = 'Bill-to Phone No.';
                    ApplicationArea = All;
                }
                field("Bill-to Email"; "Bill-to Email")
                {
                    ToolTip = 'Bill-to Email';
                    ApplicationArea = All;
                }
            }
            part(Control5; "NTN Bill Payment Line List")
            {
                SubPageLink = "Document No." = FIELD("No.");
                ApplicationArea = All;
            }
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
        area(navigation)
        {
            group(Action103)
            {
                Visible = false;
                action(viewcc)
                {
                    Caption = 'View Credit Card information';
                    Image = CreditCard;
                    Promoted = true;
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        ViewPage: Page "NTN Bill Payment View CC";
                    begin
                        ViewPage.SetCCNumber("Credit Card Number", "Credit Card Holder Name", "Credit Card Expiry Month",
                        "Credit Card Expiry Year", "Credit Card Type", "CC Pass Phase", "CC Pass Salts");

                        ViewPage.Run;
                    end;
                }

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
                action(dataupdate)
                {
                    ApplicationArea = All;
                    Caption = 'data Update';
                    Image = CreditCard;
                    Promoted = TRUE;
                    PromotedCategory = Process;
                    PromotedIsBig = TRUE;
                    PromotedOnly = TRUE;
                    Visible = false;
                    trigger OnAction()
                    begin
                        IF Rec."No." = '100014' THEN begin
                            Rec."QIX Posted Deposit No." := 'BDEP19557';
                            Rec.Modify();
                        END ELSE BEGIN
                            Rec."QIX Posted Deposit No." := 'BDEP19557';
                            Rec.Modify();
                        end;
                    end;

                }
            }
        }
    }

    var
        ccno: Text[250];
}