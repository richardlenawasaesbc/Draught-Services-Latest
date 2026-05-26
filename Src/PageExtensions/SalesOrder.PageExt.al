pageextension 50049 "QIX Sales Order" extends "Sales Order"
{
    // //CD  Add code on OnValidate of Deposit Entry No.  & Deposit Entry
    //       Add variable DepositEntryT = Record = Deposit Entry
    //       Add TextConstants
    //       Add Local Function "UpdateHeader"
    //       "Release" menu choice goes to Sales Document Release for CD
    //       Add call to UpdateHeader on several field related to deposits
    //             Deposit Entry No.    Deposit Correction
    // //CD37.02   Added the Posted Deposit field
    // 
    // AXJST00003 - Customer Master
    //   08/31/04 - Added new tab Additional Info and Chain codes to it
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type, Blanket Order No., Applies-to Doc. Type, Applies-to Doc. No.
    //              to the Additional Info tab
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXJST00020 - Installation Code
    //   09/01/04 - Added new field Installation Code to the Additional Info tab
    // 
    // AXJST00022 - Blanket Sales Order Requirements
    //   09/01/04 - Added new fields Delivery Date, Frequency, Taps, No. of Stations/Bars, Access Time
    // 
    // AXJST00004 - Service Type
    //   11/03/04 - Removed Applies to Doc. Type and Applies to Doc. No. from the form
    // 
    // AXJSTDS00020 - Add Your Reference to Order Header
    //   12/01/04 - Added Your Reference (caption P.O. Number) to the General tab of the form
    // 
    // AXVBDS00026 - Make Order enhancements
    //   20050224 - new fields added to the Deposits tab: Document Date,Ext. Doc No., Posting Date, Salesperson code
    // 
    // UPG2015 19/05/2015 1CF_MBE Upgrade to NAV2015
    //                            E - Commerce functionality (Biztalk) - obsolete
    //                            CommandButton Release function calling commented and changed to run 70001 codeunit
    // 
    // 20160531 QIX-001608 AKB: Added Page Action Group "Credit Card Payment"
    //                          Added Page Actions "Complete Pre-Authorized Payment", "Set Manual Payment"
    // 20160606 QIX-001608 AKB: Correct call to BeanstreamWebServiceHandler
    // 20161019 QIX-001608 AKB: Add page update to Page Action, "Complete Pre-Authorized Payment"
    layout
    {
        modify("Your Reference")
        {
            Caption = 'P.O. Number';
        }
        addafter(Status)
        {
            field("QIX Reason Code"; Rec."Reason Code")
            {
                ApplicationArea = All;
            }
        }
        addlast(General)
        {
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
        }
        addafter(Control1900201301)
        {
            group("QIX Deposits")
            {
                Caption = 'Deposits';
                field("QIX ctlDocumentDate"; Rec."Document Date")
                {
                    ApplicationArea = All;
                }
                field("QIX External Document No.1"; Rec."External Document No.")
                {
                    ApplicationArea = All;
                }
                field("QIX Posting Date1"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                }
                field("QIX Deposit Entry No."; Rec."QIX Deposit Entry No.")
                {
                    Editable = "Deposit Entry No.Editable";
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        //CD
                        UpdateHeader();
                    end;
                }
                field("QIX Deposit Entry"; Rec."QIX Deposit Entry")
                {
                    Visible = "Deposit EntryVisible";
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        DepositEntryOnAfterValidate();
                    end;
                }
                field("QIX Deposit Posting Date"; Rec."QIX Deposit Posting Date")
                {
                    Editable = "Deposit Posting DateEditable";
                    ApplicationArea = All;
                }
                field("QIX Deposit Document No."; Rec."QIX Deposit Document No.")
                {
                    Editable = "Deposit Document No.Editable";
                    Visible = "Deposit Document No.Visible";
                    ApplicationArea = All;
                }
                field("QIX Deposit Entry Doc. No."; Rec."QIX Deposit Entry Doc. No.")
                {
                    Visible = "Deposit Entry Doc. No.Visible";
                    ApplicationArea = All;
                }
                field("QIX Deposit Amount"; Rec."QIX Deposit Amount")
                {
                    Editable = "Deposit AmountEditable";
                    Visible = "Deposit AmountVisible";
                    ApplicationArea = All;
                }
                field("QIX Deposit Entry Amount"; Rec."QIX Deposit Entry Amount")
                {
                    Editable = "Deposit Entry AmountEditable";
                    Visible = "Deposit Entry AmountVisible";
                    ApplicationArea = All;
                }
                field("QIX Deposit Amount Applied"; Rec."QIX Deposit Amount Applied")
                {
                    Editable = "Deposit Amount AppliedEditable";
                    Visible = "Deposit Amount AppliedVisible";
                    ApplicationArea = All;
                }
                field("QIX Deposit Correction"; Rec."QIX Deposit Correction")
                {
                    Visible = "Deposit CorrectionVisible";
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        //CD
                        UpdateHeader();
                    end;
                }
                field("QIX Deposit Bank Account"; Rec."QIX Deposit Bank Account")
                {
                    Visible = "Deposit Bank AccountVisible";
                    ApplicationArea = All;
                }
                field("QIX Salesperson Code1"; Rec."Salesperson Code")
                {
                    ApplicationArea = All;
                }
            }
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                field("QIX Chain Codes"; Rec."QIX Chain Codes")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("QIX Service Type"; Rec."QIX Service Type")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("QIX Blanket Order No."; Rec."QIX Blanket Order No.")
                {
                    Editable = true;
                    ApplicationArea = All;
                }
                field("QIX Installation Code"; Rec."QIX Installation Code")
                {
                    ApplicationArea = All;
                }
                field("QIX Delivery Day"; Rec."QIX Delivery Day")
                {
                    ApplicationArea = All;
                }
                field("QIX Frequency"; Rec."QIX Frequency")
                {
                    ApplicationArea = All;
                }
                field("QIX Taps"; Rec."QIX Taps")
                {
                    ApplicationArea = All;
                }
                field("QIX No. of Stations/Bars"; Rec."QIX No. of Stations/Bars")
                {
                    ApplicationArea = All;
                }
                field("QIX Access Time"; Rec."QIX Access Time")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {

        addbefore(Release)
        {
            action("QIX Release")
            {
                ApplicationArea = Suite;
                Caption = 'Re&lease';
                RunObject = codeunit "QIX Release Sales Doc. for CD";
                Image = ReleaseDoc;
                Promoted = true;
                PromotedCategory = Category5;
                PromotedIsBig = true;
                PromotedOnly = true;
                ShortcutKey = 'Ctrl+F9';
                ToolTip = 'Release the document to the next stage of processing. You must reopen the document before you can make changes to it.';
            }
        }

        addbefore(SendApprovalRequest)
        {
            group("QIX Web Credit Card Payment")
            {
                Caption = 'Web Credit Card Payment';
                Image = AuthorizeCreditCard;

                action("QIX Complete Pre-Authorized Payment")
                {
                    ApplicationArea = All;
                    Caption = 'Complete Pre-Authorized Payment';
                    Image = Payment;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = true;

                    trigger OnAction()
                    var
                        //BeanstreamWebServiceHandler: Codeunit "QIX Sales Order Web Serv Hndl";
                        QIXSalesOrderChargeCardMgt: Codeunit "QIX NTN Bill Pmt Card Mgt";
                    begin
                        //<QIX02.01.02AKB>
                        //Rec.TestField(Status, Rec.Status::Released);
                        // with BeanstreamWebServiceHandler do begin
                        //     SetShowErrors(true);
                        //     if CheckWebOrderDetail(Rec) then
                        //         Run(Rec);
                        // end;

                        Rec.TestField(Status, Rec.Status::Released);
                        SalesOrderPaymentChargeType := SalesOrderPaymentChargeType::"Charge Sales Order";

                        CLEAR(QIXSalesOrderChargeCardMgt);
                        QIXSalesOrderChargeCardMgt.SetSalesOrderExecutionParameters(Rec, SalesOrderPaymentChargeType, TRUE, TRUE);
                        QIXSalesOrderChargeCardMgt.ChargeSalesOrderChargeCard();
                        CurrPage.Update(false);
                    end;
                }
                action("QIX Set Manual Payment")
                {
                    ApplicationArea = All;
                    Caption = 'Set Manual Payment';
                    Image = PaymentJournal;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    var
                        BeanstreamWebServiceHandler: Codeunit "QIX Sales Order Web Serv Hndl";
                    begin
                        TestField(Status, Status::Released);
                        with BeanstreamWebServiceHandler do begin
                            SetShowErrors(true);
                            SetWebOrderDetailManual(Rec);
                        end;
                    end;
                }
                action("QIX Web Order Detail")
                {
                    ApplicationArea = All;
                    Caption = 'Web Order Detail';
                    Image = Action;
                    Promoted = true;
                    PromotedCategory = Category4;
                    RunObject = Page "NTN Web Order Detail Card";
                    RunPageLink = "No." = field("No.");
                }
            }
        }

        modify(Release)
        {
            Enabled = false;
            Visible = false;
        }
    }

    var
        [InDataSet]
        "Deposit Document No.Visible": Boolean;
        [InDataSet]
        "Deposit AmountVisible": Boolean;
        [InDataSet]
        "Deposit Amount AppliedVisible": Boolean;
        [InDataSet]
        DepositAmtAppliedVisible: Boolean;
        [InDataSet]
        "Deposit EntryVisible": Boolean;
        [InDataSet]
        "Deposit Entry Doc. No.Visible": Boolean;
        [InDataSet]
        "Deposit Entry AmountVisible": Boolean;
        [InDataSet]
        "Deposit CorrectionVisible": Boolean;
        [InDataSet]
        "Deposit Bank AccountVisible": Boolean;
        [InDataSet]
        "Deposit Entry No.Editable": Boolean;
        [InDataSet]
        "Deposit Posting DateEditable": Boolean;
        [InDataSet]
        "Deposit Amount AppliedEditable": Boolean;
        [InDataSet]
        "Deposit Entry AmountEditable": Boolean;
        [InDataSet]
        "Deposit AmountEditable": Boolean;
        [InDataSet]
        "Deposit Document No.Editable": Boolean;
        CDText000: Label 'You can not enter a deposit when the order is already applied to a deposit.  Remove the applied deposit first.';
        CDText001: Label 'You will be removing the Deposit Entry Values.  Do you want to continue?';
        CDText002: Label 'You will be removing the Applied Deposit Values.  Do you want to continue?';
        CDText003: Label 'You must uncheck the Deposit Correction field if you are entering a new deposit.';
        DepositEntryT: Record "QIX Deposit Entry";

    trigger OnOpenPage()
    begin
        "Deposit Document No.Editable" := true;
        "Deposit AmountEditable" := true;
        "Deposit Entry AmountEditable" := true;
        "Deposit Amount AppliedEditable" := true;
        "Deposit Posting DateEditable" := true;
        "Deposit Entry No.Editable" := true;
        "Deposit Bank AccountVisible" := true;
        "Deposit CorrectionVisible" := true;
        "Deposit Entry AmountVisible" := true;
        "Deposit Entry Doc. No.Visible" := true;
        "Deposit EntryVisible" := true;
        DepositAmtAppliedVisible := true;
        "Deposit Amount AppliedVisible" := true;
        "Deposit AmountVisible" := true;
        "Deposit Document No.Visible" := true;
    end;

    trigger OnAfterGetRecord()
    begin
        OnAfterGetCurrRecordOld;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        OnAfterGetCurrRecordOld;
    end;

    procedure UpdateHeader()
    begin
        //CD
        if Rec."QIX Deposit Entry" = true then begin       //QIX Deposit Entry No. should be 0
            "Deposit Entry No.Editable" := false;
            "Deposit Posting DateEditable" := false;
            "Deposit Document No.Visible" := false;
            "Deposit AmountVisible" := false;
            "Deposit Amount AppliedVisible" := false;
            DepositAmtAppliedVisible := false;
            "Deposit Amount AppliedEditable" := false;

            "Deposit EntryVisible" := true;
            "Deposit Entry Doc. No.Visible" := true;
            "Deposit Entry AmountVisible" := true;
            if Rec."QIX Deposit Correction" = true then
                Error(CDText003)
            else begin
                "Deposit CorrectionVisible" := false;
                "Deposit Bank AccountVisible" := false;
            end;
            if Rec."QIX Deposit Jnl Line No." <> 0 then begin
                "Deposit Entry AmountEditable" := false;
                "Deposit AmountEditable" := false;
            end else begin
                //CD4
                "Deposit Entry AmountEditable" := true;
                "Deposit Entry AmountVisible" := true;
                "Deposit AmountVisible" := false;
            end;
        end else begin     //Deposit Entry is False ....  Deposit Entry No. may be 0 or <> 0
            if Rec."QIX Deposit Entry No." = 0 then begin
                "Deposit Entry No.Editable" := true;
                "Deposit Document No.Visible" := true;
                "Deposit AmountVisible" := true;
                "Deposit Amount AppliedVisible" := true;
                DepositAmtAppliedVisible := true;
                "Deposit Amount AppliedEditable" := true;

                "Deposit EntryVisible" := true;
                "Deposit Entry Doc. No.Visible" := false;
                "Deposit Entry AmountVisible" := false;
                "Deposit Entry AmountVisible" := false;
                "Deposit CorrectionVisible" := true;

                if Rec."QIX Deposit Correction" = true then
                    "Deposit Bank AccountVisible" := true
                else
                    "Deposit Bank AccountVisible" := false;
            end else begin   // <>0
                "Deposit Entry No.Editable" := true;
                "Deposit Document No.Visible" := true;
                "Deposit Document No.Editable" := false;
                "Deposit AmountVisible" := true;
                "Deposit Amount AppliedVisible" := true;
                "Deposit Amount AppliedEditable" := true;
                DepositAmtAppliedVisible := true;

                "Deposit EntryVisible" := false;
                "Deposit Entry Doc. No.Visible" := false;
                "Deposit Entry AmountVisible" := false;
                "Deposit Entry AmountVisible" := false;
                "Deposit CorrectionVisible" := true;
                if Rec."QIX Deposit Correction" = true then
                    "Deposit Bank AccountVisible" := true
                else
                    "Deposit Bank AccountVisible" := false;

            end;
        end;
    end;

    local procedure OnAfterGetCurrRecordOld()
    begin
        xRec := Rec;
        //CD
        UpdateHeader();

    end;

    procedure DepositEntryOnAfterValidate()
    begin
        //CD
        UpdateHeader();
    end;

    var
        SalesOrderPaymentChargeType: Enum "QIX NTN Bill Payment Charge";
}

