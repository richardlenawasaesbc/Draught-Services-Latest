page 50095 "QIX Postedd NTN Bill Pmt List"
{
    // version DVPW18.33.00

    // DVPBR20170503 - Added "Web Transaction No." to the list view.
    // DVPAM20170913 - Added Web Holding Add. Info button on the ribbon

    Caption = 'Posted NTN Bill Payment List';
    CardPageID = "QIX Posted NTN Bill Pmt Card";
    Editable = false;
    InsertAllowed = FALSE;
    ModifyAllowed = FALSE;
    DeleteAllowed = FALSE;
    PageType = List;
    UsageCategory = Lists;
    ApplicationArea = All;
    SourceTable = "NTN Bill Payment Header";
    SourceTableView = WHERE("QIX Card Charged" = FILTER(TRUE));

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("No."; "No.")
                {
                    ToolTip = 'No.';
                    ApplicationArea = All;
                }
                field("Web Transaction No."; "Web Transaction No.")
                {
                    ToolTip = 'Web Transaction No.';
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
                field("Credit Card Holder Name"; "Credit Card Holder Name")
                {
                    ToolTip = 'Credit Card Holder Name';
                    ApplicationArea = All;
                }
                field("Credit Card Number"; "Credit Card Number")
                {
                    ToolTip = 'Credit Card Number';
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
                field("Bill-to Contact"; "Bill-to Contact")
                {
                    ToolTip = 'Bill-to Contact';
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
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action("Bill Payment Holding Add. Info.")
            {
                Caption = 'Bill Payment Holding Add. Info.';
                Image = Document;
                Promoted = true;
                PromotedCategory = Category4;
                RunObject = Page "NTN Web Holding Add. Info";
                RunPageLink = Type = CONST("Bill Payment Online"),
                              "Reference Document No." = FIELD("No.");
                ApplicationArea = All;
            }
        }
    }
}