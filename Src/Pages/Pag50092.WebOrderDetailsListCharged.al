page 50092 "NTN WebOrderDetailList Charged"
{
    Caption = 'NTN Web Order Detail List - Charged';
    CardPageID = "NTN WebOrderDetailCard Charged";
    Editable = false;
    PageType = List;
    UsageCategory = History;
    ApplicationArea = All;
    SourceTable = "NTN Web Order Detail";
    SourceTableView = where("QIX Card Charged" = Filter(true));

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'No.';
                    ApplicationArea = All;
                }
                field("Web Order No."; Rec."Web Order No.")
                {
                    ToolTip = 'Web Order No.';
                    ApplicationArea = All;
                }
                field("Web Shopper ID"; Rec."Web Shopper ID")
                {
                    ToolTip = 'Web Shopper ID';
                    ApplicationArea = All;
                }
                field("Web Customer No."; Rec."Web Customer No.")
                {
                    ToolTip = 'Web Customer No.';
                    ApplicationArea = All;
                }
                field("Web Date Posted"; Rec."Web Date Posted")
                {
                    ToolTip = 'Web Date Posted';
                    ApplicationArea = All;
                }
                field("Web Credit Card Type"; Rec."Web Credit Card Type")
                {
                    ToolTip = 'Web Credit Card Type';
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
    }
    actions
    {
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SETRANGE("QIX Card Charged", TRUE);
        Rec.FilterGroup(0);
    end;
}