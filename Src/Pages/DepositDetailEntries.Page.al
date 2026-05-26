page 70001 "QIX Deposit Detail Entries"
{
    Caption = 'Deposit Detail Entries';
    Editable = false;
    PageType = List;
    SourceTable = "QIX Deposit Detail Entry";

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                ShowCaption = false;
                field("Entry No."; "Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Posting Date"; "Posting Date")
                {
                    ApplicationArea = All;
                }
                field("Document No."; "Document No.")
                {
                    ApplicationArea = All;
                }
                field("Deposit Amount"; "Deposit Amount")
                {
                    ApplicationArea = All;
                }
                field("G/L Account"; "G/L Account")
                {
                    ApplicationArea = All;
                }
                field("Source Code"; "Source Code")
                {
                    ApplicationArea = All;
                }
                field("Reason Code"; "Reason Code")
                {
                    ApplicationArea = All;
                }
                field("User ID"; "User ID")
                {
                    ApplicationArea = All;
                }
                field("Deposit Correction"; "Deposit Correction")
                {
                    ApplicationArea = All;
                }
                field("Shortcut Dimension 1 Code"; "Shortcut Dimension 1 Code")
                {
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Shortcut Dimension 2 Code"; "Shortcut Dimension 2 Code")
                {
                    Visible = false;
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(navigation)
        {
            group(Entry)
            {
                Caption = 'Entry';
                action("Show Ledger Line")
                {
                    Caption = 'Show Ledger Line';
                    RunObject = Page "Customer Ledger Entries";
                    RunPageLink = "Document No." = FIELD("Document No.");
                    RunPageView = SORTING("Document No.", "Document Type", "Customer No.")
                                  WHERE("Document Type" = CONST(Invoice));
                    ApplicationArea = All;
                }
                action("Show &Posted Document")
                {
                    Caption = 'Show &Posted Document';
                    RunObject = Page "Posted Sales Invoice";
                    RunPageLink = "No." = FIELD("Document No.");
                    RunPageView = SORTING("No.");
                    ApplicationArea = All;
                }
            }
        }
        area(processing)
        {
            action("&Navigate")
            {
                Caption = '&Navigate';
                Promoted = true;
                PromotedCategory = Process;
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Navigate.SetDoc("Posting Date", "Document No.");
                    Navigate.Run;
                end;
            }
        }
    }

    var
        Navigate: Page Navigate;
}

