page 70002 "QIX Deposit Setup"
{
    // //CD37.02  Add the new field Auto Attach the first deposit

    Caption = 'Deposit Setup';
    PageType = Card;
    SourceTable = "QIX Deposit Setup";
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(Control1)
            {
                ShowCaption = false;
                group(Control1000000000)
                {
                    ShowCaption = false;
                    field("Journal Template Name"; "Journal Template Name")
                    {
                        ApplicationArea = All;
                    }
                    field("Journal Batch Name"; "Journal Batch Name")
                    {
                        ApplicationArea = All;

                        trigger OnLookup(var Text: Text): Boolean
                        begin
                            GenJnlBatch.SetRange("Journal Template Name", "Journal Template Name");
                            GenJnlBatch.FilterGroup := 0;
                            if PAGE.RunModal(0, GenJnlBatch) = ACTION::LookupOK then
                                "Journal Batch Name" := GenJnlBatch.Name;
                        end;
                    }
                    field("Bal. Account Type"; "Bal. Account Type")
                    {
                        ApplicationArea = All;
                    }
                    field("Bal. Account No."; "Bal. Account No.")
                    {
                        ApplicationArea = All;
                    }
                    field("Source Code"; "Source Code")
                    {
                        ApplicationArea = All;
                    }
                    field("Ledger Application Source Code"; "Ledger Application Source Code")
                    {
                        ApplicationArea = All;
                    }
                    field("Auto Attach First Deposit"; "Auto Attach First Deposit")
                    {
                        ToolTip = 'Check here for first deposit to automatically apply when you post the Sales Order.  Additional deposits to the same sales order are applied from the customer ledger area.';
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    actions
    {
    }

    var
        GenJnlBatch: Record "Gen. Journal Batch";
}

