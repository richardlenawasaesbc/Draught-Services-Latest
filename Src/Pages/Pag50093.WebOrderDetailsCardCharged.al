page 50093 "NTN WebOrderDetailCard Charged"
{
    Caption = 'NTN Web Order Detail Card - Charged';
    Editable = false;
    PageType = Card;
    SourceTable = "NTN Web Order Detail";
    SourceTableView = where("QIX Card Charged" = Filter(true));

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                Editable = false;
                field("No."; Rec."No.")
                {
                    ToolTip = 'No.';
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Web Order No."; Rec."Web Order No.")
                {
                    ToolTip = 'Web Order No.';
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Navision Web Contact No."; Rec."Navision Web Contact No.")
                {
                    ToolTip = 'Navision Web Contact No.';
                    ApplicationArea = All;
                }
                field("Web Customer No."; Rec."Web Customer No.")
                {
                    ToolTip = 'Web Customer No.';
                    ApplicationArea = All;
                }
                field("Web Customer E-mail"; Rec."Web Customer E-mail")
                {
                    ToolTip = 'Web Customer E-mail';
                    ApplicationArea = All;
                }
                field("Web Date Posted"; Rec."Web Date Posted")
                {
                    ToolTip = 'Web Date Posted';
                    ApplicationArea = All;
                }
                field("Initial Web Order No."; Rec."Initial Web Order No.")
                {
                    ToolTip = 'Initial Web Order No.';
                    ApplicationArea = All;
                }
                field("Coupon No."; Rec."Coupon No.")
                {
                    ToolTip = 'Coupon No.';
                    ApplicationArea = All;
                }
                field("Promotion No."; Rec."Promotion No.")
                {
                    ToolTip = 'Promotion No.';
                    ApplicationArea = All;
                }
                field("Bill-to Phone No."; Rec."Bill-to Phone No.")
                {
                    ToolTip = 'Bill-to Phone No.';
                    ApplicationArea = All;
                }
                field("Bill-to Email"; Rec."Bill-to Email")
                {
                    ToolTip = 'Bill-to Email';
                    ApplicationArea = All;
                }
                field("Ship-to Phone No."; Rec."Ship-to Phone No.")
                {
                    ToolTip = 'Ship-to Phone No.';
                    ApplicationArea = All;
                }
                field("Ship-to Email"; Rec."Ship-to Email")
                {
                    ToolTip = 'Ship-to Email';
                    ApplicationArea = All;
                }
                field("Pay in Store"; Rec."Pay in Store")
                {
                    ToolTip = 'Pay in Store';
                    ApplicationArea = All;
                }
                field("Pick up in Store"; Rec."Pick up in Store")
                {
                    ToolTip = 'Pick up in Store';
                    ApplicationArea = All;
                }
                field("Pick up Store Location"; Rec."Pick up Store Location")
                {
                    ToolTip = 'Pick up Store Location';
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
            group(" Payment")
            {
                Caption = ' Payment';
                Editable = false;
                field("Web Credit Card No."; Rec."Web Credit Card No.")
                {
                    ToolTip = 'Web Credit Card No.';
                    ExtendedDatatype = Masked;
                    ApplicationArea = All;
                }
                field("Web Credit Card Type"; Rec."Web Credit Card Type")
                {
                    ToolTip = 'Web Credit Card Type';
                    ApplicationArea = All;
                }
                field("Web Credit Card Expiry Month"; Rec."Web Credit Card Expiry Month")
                {
                    ToolTip = 'Web Credit Card Expiry Month';
                    ApplicationArea = All;
                }
                field("Web Credit Card Expiry Year"; Rec."Web Credit Card Expiry Year")
                {
                    ToolTip = 'Web Credit Card Expiry Year';
                    ApplicationArea = All;
                }
                field("Web Credit Card Holder Name"; Rec."Web Credit Card Holder Name")
                {
                    ToolTip = 'Web Credit Card Holder Name';
                    ApplicationArea = All;
                }
                field("CC Authorization Code"; Rec."CC Authorization Code")
                {
                    ToolTip = 'CC Authorization Code';
                    ApplicationArea = All;
                }
                field("CC Transaction ID"; Rec."CC Transaction ID")
                {
                    ToolTip = 'CC Transaction ID';
                    ApplicationArea = All;
                }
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
            }
            group(PayPal)
            {
                Caption = 'PayPal';
                Editable = false;
                field("On PayPal Account"; Rec."On PayPal Account")
                {
                    ToolTip = 'On PayPal Account';
                    ApplicationArea = All;
                }
                field("PP Transaction ID"; Rec."PP Transaction ID")
                {
                    ToolTip = 'PP Transaction ID';
                    ApplicationArea = All;
                }
            }
            group(Submission)
            {
                Caption = 'Submission';
                Editable = false;
                part("DVPNTN Web Order Sub. Detail"; "NTN Web Order Sub. Detail")
                {
                    Caption = 'NTN Web Order Sub. Detail';
                    SubPageLink = "Web Order Details No." = FIELD("No.");
                    ApplicationArea = All;
                }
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
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SETRANGE("QIX Card Charged", TRUE);
        Rec.FilterGroup(0);
    end;
}