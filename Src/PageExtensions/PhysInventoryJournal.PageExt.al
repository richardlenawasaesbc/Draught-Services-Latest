pageextension 50021 "QIX Phys. Inventory Journal" extends "Phys. Inventory Journal"
{
    // AX00036SHR
    //   20070814 - Added new menu item 'Create Labels' and seperator to Functions Button.
    actions
    {
        addafter(CalculateCountingPeriod)
        {
            separator("QIX Action1000000000")
            {
            }
            action("QIX Create &Labels")
            {
                Caption = 'Create &Labels';
                ApplicationArea = All;

                trigger OnAction()
                var
                    lrecItemBuffer: Record "QIX Item Buffer";
                    lrecItemJournalLine: Record "Item Journal Line";
                    ltconNoItems: Label 'No Items exists in the inventory journal.';
                begin
                    lrecItemBuffer.Reset;
                    lrecItemBuffer.SetRange("User ID", UserId);
                    lrecItemBuffer.DeleteAll;
                    lrecItemJournalLine.Reset;
                    lrecItemJournalLine.SetRange("Journal Template Name", "Journal Template Name");
                    lrecItemJournalLine.SetRange("Journal Batch Name", "Journal Batch Name");
                    if lrecItemJournalLine.Find('-') then begin
                        repeat
                            lrecItemBuffer."Line No." := lrecItemJournalLine."Line No.";
                            lrecItemBuffer."Item No." := lrecItemJournalLine."Item No.";
                            lrecItemBuffer.Description := lrecItemJournalLine.Description;
                            lrecItemBuffer."User ID" := UserId;
                            /*
                            lrecItemBuffer."Original Quantity" := lrecItemJournalLine.Quantity;
                            lrecItemBuffer."Quantity to Print" := lrecItemJournalLine.Quantity;
                            */
                            lrecItemBuffer."Original Quantity" := lrecItemJournalLine."Qty. (Calculated)";
                            lrecItemBuffer."Quantity to Print" := 1;

                            lrecItemBuffer.Insert;
                        until lrecItemJournalLine.Next = 0;
                        PAGE.Run(50003, lrecItemBuffer);
                    end else begin
                        Error(ltconNoItems);
                    end;

                end;
            }
        }
    }
}

