page 70000 "QIX Deposit Entry"
{
    // //CD      Added a new menu item on the Application button
    // //CD37.02 Allow the Sales Order No. to be edited.  Added global codeunit and code on OnModify
    // 
    // AXJST00004 - Service Type
    //   11/03/04 - Added Service Type to the page
    // 
    // QIX01.01.01 21/05/2015 1CF_MBE Upgrade to NAV2015
    //                             CommandButton Dimensions reimplemented

    Caption = 'Deposit Entries';
    DataCaptionFields = "Customer No.";
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = List;
    SourceTable = "QIX Deposit Entry";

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
                field(Amount; Amount)
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Remaining Amount"; "Remaining Amount")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field(Closed; Closed)
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Sales Order No."; "Sales Order No.")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        //CD37.02
                        CurrentFieldNo := FieldNo("Sales Order No.");
                    end;
                }
                field("QIX NTN Bill Payment No."; Rec."QIX NTN Bill Payment No.")
                {
                    ApplicationArea = All;
                }
                field("Reference No."; "Reference No.")
                {
                    ApplicationArea = All;
                }
                field("Entry No."; "Entry No.")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(navigation)
        {
            group(Deposits)
            {
                Caption = 'Deposits';
                action("Applied Entries")
                {
                    Caption = 'Applied Entries';
                    RunObject = Page "QIX Deposit Detail Entries";
                    RunPageLink = "Deposit Entry No." = FIELD("Entry No.");
                    RunPageView = SORTING("Deposit Entry No.");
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
        //CD37.02
        EditDepositCU.EditDeposit(Rec, CurrentFieldNo);
        exit(false);
    end;

    var
        Navigate: Page Navigate;
        EditDepositCU: Codeunit "QIX Deposit Jnl.-Post Line";
        CurrentFieldNo: Integer;
}

