codeunit 70030 "QIX Miniform Phys. Jnl ListDS"
{
    // QIX01.01.01 03/06/15 1CF_MBE Upgrade to NAV2015
    //                   XMLDOMMgmt codeunit changed to XMLDOMMgt codeunit 6224 "XML DOM Management"
    //                   MiniformMgmt.Initialize parameters changed
    //                     OnRun
    //                     LOCAL SendForm

    TableNo = "Miniform Header";

    trigger OnRun()
    var
        MiniformMgmt: Codeunit "Miniform Management";
    begin
        //>> QIX01.01.01_MBE Start
        //MiniformMgmt.Initialize(MiniformHeader,Rec,DOMxmlin,ReturnedNode,RootNode,XMLDOMMgmt,ADCSCommunication,LoginID,CurrentCode,
        //StackCode,LocationFilter);
        MiniformMgmt.Initialize(
          MiniformHeader, Rec, DOMxmlin, ReturnedNode,
          RootNode, XMLDOMMgt, ADCSCommunication, ADCSUserId,
          CurrentCode, StackCode, WhseEmpId, LocationFilter);
        //<< QIX01.01.01_MBE End

        if Code <> CurrentCode then
            PrepareData
        else
            ProcessSelection;

        Clear(DOMxmlin);
    end;

    var
        MiniformHeader: Record "Miniform Header";
        MiniformHeader2: Record "Miniform Header";
        ItemJournalBatch: Record "Item Journal Batch";
        DOMxmlin: DotNet XmlDocument;
        ReturnedNode: DotNet XmlNode;
        RootNode: DotNet XmlNode;
        InvSetup: Record "Inventory Setup";
        Text000: Label 'Function not Found';
        Text006: Label 'No input Node found';
        ADCSCommunication: Codeunit "ADCS Communication";
        ADCSNASStartup: Codeunit "ADCS Management";
        XMLDOMMgt: Codeunit "XML DOM Management";
        TextValue: Text[250];
        LocationFilter: Text[250];
        Text007: Label 'Record not found';
        CurrentCode: Text[250];
        PreviousCode: Text[250];
        StackCode: Text[250];
        Remark: Text[250];
        ActiveInputField: Integer;
        Text009: Label 'No Documents found';
        RecRef: RecordRef;
        ADCSUserId: Text[250];
        WhseEmpId: Text[250];

    local procedure ProcessSelection()
    var
        TableNo: Integer;
        RecordId: RecordID;
        FuncGroup: Record "Miniform Function Group";
    begin
        if XMLDOMMgt.FindNode(RootNode, 'Header/Input', ReturnedNode) then
            //>> QIX01.01.01_MBE Start
            //TextValue := ReturnedNode.text
            TextValue := ReturnedNode.InnerText
        //<< QIX01.01.01_MBE End
        else
            Error(Text006);

        Evaluate(TableNo, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'TableNo'));
        RecRef.Open(TableNo);
        Evaluate(RecordId, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'RecordID'));
        if RecRef.Get(RecordId) then begin
            RecRef.SetTable(ItemJournalBatch);
            ItemJournalBatch.SetRange("Journal Template Name", ItemJournalBatch."Journal Template Name");
            RecRef.GetTable(ItemJournalBatch);
            ADCSCommunication.SetRecRef(RecRef);
        end else begin
            ADCSCommunication.RunPreviousMiniform(DOMxmlin);
            exit;
        end;

        FuncGroup.KeyDef := ADCSCommunication.GetFunctionKey(MiniformHeader.Code, TextValue);
        ActiveInputField := 1;

        case FuncGroup.KeyDef of
            FuncGroup.KeyDef::Esc:
                ADCSCommunication.RunPreviousMiniform(DOMxmlin);

            FuncGroup.KeyDef::First:
                ADCSCommunication.FindRecRef(0, MiniformHeader."No. of Records in List");

            FuncGroup.KeyDef::LnDn:
                if not ADCSCommunication.FindRecRef(1, MiniformHeader."No. of Records in List") then
                    Remark := Text009;

            FuncGroup.KeyDef::LnUp:
                ADCSCommunication.FindRecRef(2, MiniformHeader."No. of Records in List");

            FuncGroup.KeyDef::Last:
                ADCSCommunication.FindRecRef(3, MiniformHeader."No. of Records in List");

            FuncGroup.KeyDef::PgDn:
                if not ADCSCommunication.FindRecRef(4, MiniformHeader."No. of Records in List") then
                    Remark := Text009;

            FuncGroup.KeyDef::PgUp:
                ADCSCommunication.FindRecRef(5, MiniformHeader."No. of Records in List");

            FuncGroup.KeyDef::Input:
                begin
                    ADCSCommunication.IncreaseStack(DOMxmlin, MiniformHeader.Code);
                    ADCSCommunication.GetNextMiniForm(MiniformHeader, MiniformHeader2);
                    MiniformHeader2.SaveXMLin(DOMxmlin);
                    CODEUNIT.Run(MiniformHeader2."Handling Codeunit", MiniformHeader2);
                end;
            else
                Error(Text000);
        end;

        if not (FuncGroup.KeyDef in [FuncGroup.KeyDef::Esc, FuncGroup.KeyDef::Input]) then
            SendForm(ActiveInputField);
    end;

    local procedure PrepareData()
    begin
        with ItemJournalBatch do begin
            Reset;
            InvSetup.Get;
            InvSetup.TestField("QIX ADCS Journal Template Name");
            ItemJournalBatch.SetFilter("Journal Template Name", InvSetup."QIX ADCS Journal Template Name");

            if not Find('-') then begin
                if ADCSCommunication.GetNodeAttribute(ReturnedNode, 'RunReturn') = '0' then begin
                    ADCSNASStartup.SendError(Text009);
                    exit;
                end;
                ADCSCommunication.DecreaseStack(DOMxmlin, PreviousCode);
                MiniformHeader2.Get(PreviousCode);
                MiniformHeader2.SaveXMLin(DOMxmlin);
                CODEUNIT.Run(MiniformHeader2."Handling Codeunit", MiniformHeader2);
            end else begin
                RecRef.GetTable(ItemJournalBatch);
                ADCSCommunication.SetRecRef(RecRef);
                ActiveInputField := 1;
                SendForm(ActiveInputField);
            end;
        end;
    end;

    local procedure SendForm(InputField: Integer)
    begin
        //>> QIX01.01.01_MBE Start
        //ADCSCommunication.EncodeMiniForm(MiniformHeader,StackCode,DOMxmlin,InputField,Remark,LoginID);
        ADCSCommunication.EncodeMiniForm(MiniformHeader, StackCode, DOMxmlin, InputField, Remark, ADCSUserId);
        //<< QIX01.01.01_MBE End
        ADCSCommunication.GetReturnXML(DOMxmlin);
        ADCSNASStartup.SendXMLReply(DOMxmlin);
    end;

}

