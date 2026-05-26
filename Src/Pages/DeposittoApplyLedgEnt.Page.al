page 70003 "QIX Deposit to Apply Ledg Ent."
{
    // //CD   Copy of page 25 "Customer Ledger Entries"
    //        Added the new deposit fields to the page
    //        Made Remaining Amount ($) visible
    //        The menu choice to Post Deposit Application points to a new
    //           codeunit set as a local variable within the menu OnPush trigger
    // 
    // AXJST00006 - Bank Deposit
    //   02/02/05 - Added External Document No. and Reference No. to the end of the page
    // 
    // QIX01.01.01 21/05/2015 1CF_MBE Upgrade to NAV2015
    //                             CommandButton Dimensions reimplemented

    Caption = 'Deposit to Apply Ledg Entries';
    DataCaptionFields = "Customer No.";
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = List;
    SourceTable = "Cust. Ledger Entry";

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                ShowCaption = false;
                field("Posting Date"; "Posting Date")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Document Type"; "Document Type")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Document No."; "Document No.")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Customer No."; "Customer No.")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field(Description; Description)
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Global Dimension 1 Code"; "Global Dimension 1 Code")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Global Dimension 2 Code"; "Global Dimension 2 Code")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Salesperson Code"; "Salesperson Code")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Currency Code"; "Currency Code")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Original Amount"; "Original Amount")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Original Amt. (LCY)"; "Original Amt. (LCY)")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field(Amount; Amount)
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Amount (LCY)"; "Amount (LCY)")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Remaining Amount"; "Remaining Amount")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Remaining Amt. (LCY)"; "Remaining Amt. (LCY)")
                {
                    Editable = false;
                    Visible = true;
                    ApplicationArea = All;
                }
                field("Bal. Account Type"; "Bal. Account Type")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("QIX Apply-to Deposit Entry No."; "QIX Apply-to Deposit Entry No.")
                {
                    ApplicationArea = All;
                }
                field("QIX Apply-to Deposit Amount"; "QIX Apply-to Deposit Amount")
                {
                    ApplicationArea = All;
                }
                field("QIX Update Posted Invoice"; "QIX Update Posted Invoice")
                {
                    ApplicationArea = All;
                }
                field("Bal. Account No."; "Bal. Account No.")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Due Date"; "Due Date")
                {
                    ApplicationArea = All;
                }
                field("Pmt. Discount Date"; "Pmt. Discount Date")
                {
                    ApplicationArea = All;
                }
                field("Pmt. Disc. Tolerance Date"; "Pmt. Disc. Tolerance Date")
                {
                    ApplicationArea = All;
                }
                field("Original Pmt. Disc. Possible"; "Original Pmt. Disc. Possible")
                {
                    ApplicationArea = All;
                }
                field("Remaining Pmt. Disc. Possible"; "Remaining Pmt. Disc. Possible")
                {
                    ApplicationArea = All;
                }
                field("Max. Payment Tolerance"; "Max. Payment Tolerance")
                {
                    ApplicationArea = All;
                }
                field(Open; Open)
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("On Hold"; "On Hold")
                {
                    ApplicationArea = All;
                }
                field("User ID"; "User ID")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Source Code"; "Source Code")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Reason Code"; "Reason Code")
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Entry No."; "Entry No.")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("External Document No."; "External Document No.")
                {
                    ApplicationArea = All;
                }
                field("QIX Reference No."; "QIX Reference No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(navigation)
        {
            group("Ent&ry")
            {
                Caption = 'Ent&ry';
                action("Reminder/Fin. Charge Entries")
                {
                    Caption = 'Reminder/Fin. Charge Entries';
                    RunObject = Page "Reminder/Fin. Charge Entries";
                    RunPageLink = "Customer Entry No." = FIELD("Entry No.");
                    RunPageView = SORTING("Customer Entry No.");
                    ApplicationArea = All;
                }
                action(Dimensions)
                {
                    AccessByPermission = TableData Dimension = R;
                    Caption = 'Dimensions';
                    Image = Dimensions;
                    ShortCutKey = 'Shift+Ctrl+D';
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        //>> QIX01.01.01_MBE Start
                        ShowDimensions;
                        CurrPage.SaveRecord;
                        //>> QIX01.01.01_MBE End
                    end;
                }
                action("Detailed &Ledger Entries")
                {
                    Caption = 'Detailed &Ledger Entries';
                    RunObject = Page "Detailed Cust. Ledg. Entries";
                    RunPageLink = "Cust. Ledger Entry No." = FIELD("Entry No."),
                                  "Customer No." = FIELD("Customer No.");
                    RunPageView = SORTING("Cust. Ledger Entry No.", "Posting Date");
                    ShortCutKey = 'Ctrl+F5';
                    ApplicationArea = All;
                }
            }
            group("&Application")
            {
                Caption = '&Application';
                action("Applied E&ntries")
                {
                    Caption = 'Applied E&ntries';
                    RunObject = Page "Applied Customer Entries";
                    RunPageOnRec = true;
                    ApplicationArea = All;
                }
                action("Apply Entries")
                {
                    Caption = 'Apply Entries';
                    RunObject = Page "Apply Customer Entries";
                    RunPageLink = "Customer No." = FIELD("Customer No."),
                                  Open = CONST(true);
                    RunPageView = SORTING("Customer No.", Open);
                    ShortCutKey = 'Shift+F9';
                    Visible = false;
                    ApplicationArea = All;
                }
                action("Post Deposit Application")
                {
                    Caption = 'Post Deposit Application';
                    ShortCutKey = 'F11';
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        CustEntryApplyPostedDeposit: Codeunit "QIX CustEntry-Apply Post. Dep.";
                    begin
                        //CD
                        TestField("QIX Apply-to Deposit Entry No.");
                        TestField("QIX Apply-to Deposit Amount");
                        CustEntryApplyPostedDeposit.Run(Rec);
                    end;
                }
            }
        }
        area(processing)
        {
            action("&Navigate")
            {
                Caption = '&Navigate';
                Image = Navigate;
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

    trigger OnModifyRecord(): Boolean
    begin
        CODEUNIT.Run(CODEUNIT::"Cust. Entry-Edit", Rec);
        exit(false);
    end;

    var
        Navigate: Page Navigate;
}

