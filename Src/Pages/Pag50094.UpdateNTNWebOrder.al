page 50094 "Update NTN Web Order Details"
{
    Caption = 'Update NTN Web Order Details';
    PageType = StandardDialog;
    SourceTable = "NTN Web Order Detail";

    layout
    {
        area(Content)
        {
            group(General)
            {
                ShowCaption = false;
                field("CC Pre-Auth Amount"; Rec."CC Pre-Auth Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'CC Pre-Auth Amount';
                    Editable = TRUE;
                }
                Field("CC Authorization Code"; Rec."CC Authorization Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'CC Authorization Code';
                    Editable = TRUE;
                }
                field("CC Response Code"; Rec."CC Response Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the CC Response Code field.', Comment = '%';
                    Editable = TRUE;
                }
                field("CC Response Message"; Rec."CC Response Message")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the CC Response Message field.', Comment = '%';
                    Editable = TRUE;
                }
                field("CC Transaction ID"; Rec."CC Transaction ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'CC Transaction ID';
                    Editable = TRUE;
                }
                field("CC Transaction Reference No."; Rec."CC Transaction Reference No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the CC Transaction Reference No. field.', Comment = '%';
                    Editable = TRUE;
                }
                field("Credit Card Pre-Auth Date"; Rec."Credit Card Pre-Auth Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Credit Card Pre-Auth Date field.', Comment = '%';
                    Editable = TRUE;
                }
                field("QIX Card Charged"; Rec."QIX Card Charged")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Card Charged field.', Comment = '%';
                    Editable = TRUE;
                }
            }
        }
    }
}