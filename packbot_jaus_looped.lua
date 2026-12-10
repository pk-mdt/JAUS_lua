-- PackBot JAUS Protocol Wireshark Dissector with Payloads (Looped)
local packbot_jaus = Proto("packbot_jaus", "PackBot Custom JAUS Protocol")

local command_codes = {
    [0x0001] = "SetComponentAuthorityAckMsg",
    [0x0002] = "ShutdownAckMsg",
    [0x0003] = "StandbyMsg",
    [0x0004] = "ResumeAckMsg",
    [0x0005] = "ResetAckMsg",
    [0x0006] = "SetEmergencyMsg",
    [0x0007] = "ClearEmergencyAckMsg",
    [0x0008] = "CreateServiceConnectionMsg",
    [0x0009] = "ConfirmServiceConnectionMsg",
    [0x000a] = "ActivateServiceConnectionAckMsg",
    [0x000b] = "SuspendServiceConnectionMsg",
    [0x000c] = "TerminateServiceConnectionAckMsg",
    [0x000d] = "RequestComponentControlMsg",
    [0x000e] = "ReleaseComponentControlMsg",
    [0x000f] = "ConfirmComponentControlMsg",
    [0x0010] = "RejectComponentControlMsg",
    [0x0011] = "SetTimeAckMsg",
    [0x01f0] = "CreateEventMsg",
    [0x01f1] = "UpdateEventMsg",
    [0x01f2] = "CancelEventAckMsg",
    [0x01f3] = "ConfirmEventRequestAckMsg",
    [0x01f4] = "RejectEventRequestAckMsg",
    [0x0200] = "SetDataLinkStateMsg",
    [0x0201] = "SetDataLinkSelectAckMsg",
    [0x0202] = "SetSelectedDataLinkStateAckMsg",
    [0x0405] = "SetWrenchEffortAckMsg",
    [0x0406] = "SetDiscreteDevicesAckMsg",
    [0x0407] = "SetGlobalVectorAckMsg",
    [0x0408] = "SetLocalVectorMsg",
    [0x040a] = "SetTravelSpeedMsg",
    [0x040c] = "SetGlobalWaypointMsg",
    [0x040d] = "SetLocalWaypointAckMsg",
    [0x040f] = "SetGlobalPathSegmentMsg",
    [0x0410] = "SetLocalPathSegmentMsg",
    [0x0601] = "SetJointEffortsMsg",
    [0x0602] = "SetJointPositionsMsg",
    [0x0603] = "SetJointVelocitiesMsg",
    [0x0604] = "SetToolPointMsg",
    [0x0605] = "SetEndEffectorPoseMsg",
    [0x0606] = "SetEndEffectorVelocityStateAckMsg",
    [0x0607] = "SetJointMotionAckMsg",
    [0x0608] = "SetEndEffectorPathMotionMsg",
    [0x0801] = "SetCameraPoseMsg",
    [0x0802] = "SelectCameraAckMsg",
    [0x0805] = "SetCameraCapabilitiesAckMsg",
    [0x0806] = "SetCameraFormatOptionsAckMsg",
    [0x0a20] = "CreateVectorKnowledgeStoreObjectsAckMsg",
    [0x0a21] = "SetVectorKnowledgeStoreFeatureClassMetadataAckMsg",
    [0x0a22] = "DeleteVectorKnowledgeStoreObjectsAckMsg",
    [0x0a24] = "TerminateVectorKnowledgeStoreDataTransferAckMsg",
    [0x0d01] = "SetPayloadDataElementMsg",
    [0x0e00] = "SpoolMissionMsg",
    [0x0e01] = "RunMissionMsg",
    [0x0e02] = "AbortMissionAckMsg",
    [0x0e03] = "PauseMissionMsg",
    [0x0e04] = "ResumeMissionMsg",
    [0x0e05] = "RemoveMessagesMsg",
    [0x0e06] = "ReplaceMessagesMsg",
    [0x2001] = "QueryComponentAuthorityAckMsg",
    [0x2002] = "QueryComponentStatusMsg",
    [0x200d] = "QueryComponentControlMsg",
    [0x2011] = "QueryTimeAckMsg",
    [0x21f0] = "QueryEventsAckMsg",
    [0x2200] = "QueryDataLinkStatusMsg",
    [0x2201] = "QuerySelectedDataLinkStatusMsg",
    [0x2202] = "QueryHeartbeatPulseMsg",
    [0x2400] = "QueryPlatformSpecificationsAckMsg",
    [0x2401] = "QueryPlatformOperationalDataAckMsg",
    [0x2402] = "QueryGlobalPoseAckMsg",
    [0x2403] = "QueryLocalPoseMsg",
    [0x2404] = "QueryVelocityStateMsg",
    [0x2405] = "QueryWrenchEffortAckMsg",
    [0x2406] = "QueryDiscreteDevicesMsg",
    [0x2407] = "QueryGlobalVectorMsg",
    [0x2408] = "QueryLocalVectorAckMsg",
    [0x240a] = "QueryTravelSpeedMsg",
    [0x240b] = "QueryWaypointCountAckMsg",
    [0x240c] = "QueryGlobalWaypointMsg",
    [0x240d] = "QueryLocalWaypointMsg",
    [0x240e] = "QueryPathSegmentCountMsg",
    [0x240f] = "QueryGlobalPathSegmentMsg",
    [0x2410] = "QueryLocalPathSegmentAckMsg",
    [0x2600] = "QueryManipulatorSpecificationsMsg",
    [0x2601] = "QueryJointEffortsMsg",
    [0x2602] = "QueryJointPositionsMsg",
    [0x2603] = "QueryJointVelocitiesAckMsg",
    [0x2604] = "QueryToolPointMsg",
    [0x2605] = "QueryJointForceMsg",
    [0x2800] = "QueryCameraPoseAckMsg",
    [0x2801] = "QueryCameraCountAckMsg",
    [0x2802] = "QueryRelativeObjectPositionAckMsg",
    [0x2804] = "QuerySelectedCameraMsg",
    [0x2805] = "QueryCameraCapabilitiesMsg",
    [0x2806] = "QueryCameraFormatOptionsAckMsg",
    [0x2807] = "QueryImageAckMsg",
    [0x2a21] = "QueryVectorKnowledgeStoreFeatureClassMetadataMsg",
    [0x2a22] = "QueryVectorKnowledgeStoreBoundsMsg",
    [0x2a23] = "QueryVectorKnowledgeStoreObjectsMsg",
    [0x2b00] = "QueryIdentificationAckMsg",
    [0x2b01] = "QueryConfigurationAckMsg",
    [0x2b02] = "QuerySubsystemListMsg",
    [0x2b03] = "QueryServicesMsg",
    [0x2d00] = "QueryPayloadInterfaceMessageAckMsg",
    [0x2d01] = "QueryPayloadDataElementMsg",
    [0x2e00] = "QuerySpoolingPreferenceAckMsg",
    [0x2e01] = "QueryMissionStatusMsg",
    [0x4001] = "ReportComponentAuthorityAckMsg",
    [0x4002] = "ReportComponentStatusAckMsg",
    [0x400d] = "ReportComponentControlAckMsg",
    [0x4011] = "ReportTimeMsg",
    [0x41f0] = "ReportEventsAckMsg",
    [0x41f1] = "EventMsg",
    [0x4200] = "ReportDataLinkStatusAckMsg",
    [0x4201] = "ReportSelectedDataLinkStatusMsg",
    [0x4202] = "ReportHeartbeatPulseAckMsg",
    [0x4400] = "ReportPlatformSpecificationsMsg",
    [0x4401] = "ReportPlatformOperationalDataAckMsg",
    [0x4402] = "ReportGlobalPoseMsg",
    [0x4403] = "ReportLocalPoseAckMsg",
    [0x4404] = "ReportVelocityStateMsg",
    [0x4405] = "ReportWrenchEffortAckMsg",
    [0x4406] = "ReportDiscreteDevicesMsg",
    [0x4407] = "ReportGlobalVectorAckMsg",
    [0x4408] = "ReportLocalVectorMsg",
    [0x440a] = "ReportTravelSpeedAckMsg",
    [0x440b] = "ReportWaypointCountAckMsg",
    [0x440c] = "ReportGlobalWaypointAckMsg",
    [0x440d] = "ReportLocalWaypointMsg",
    [0x440e] = "ReportPathSegmentCountMsg",
    [0x440f] = "ReportGlobalPathSegmentAckMsg",
    [0x4410] = "ReportLocalPathSegmentMsg",
    [0x4600] = "ReportManipulatorSpecificationsAckMsg",
    [0x4601] = "ReportJointEffortsAckMsg",
    [0x4602] = "ReportJointPositionsAckMsg",
    [0x4603] = "ReportJointVelocitiesAckMsg",
    [0x4604] = "ReportToolPointMsg",
    [0x4605] = "ReportJointForceAckMsg",
    [0x4800] = "ReportCameraPoseAckMsg",
    [0x4801] = "ReportCameraCountMsg",
    [0x4802] = "ReportRelativeObjectPositionMsg",
    [0x4804] = "ReportSelectedCameraMsg",
    [0x4805] = "ReportCameraCapabilitiesMsg",
    [0x4806] = "ReportCameraFormatOptionsMsg",
    [0x4807] = "ReportImageMsg",
    [0x4a20] = "ReportVectorKnowledgeStoreObjectsCreationMsg",
    [0x4a21] = "ReportVectorKnowledgeStoreFeatureClassMetadataAckMsg",
    [0x4a22] = "ReportVectorKnowledgeStoreBoundsAckMsg",
    [0x4a23] = "ReportVectorKnowledgeStoreObjectsAckMsg",
    [0x4a24] = "ReportVectorKnowledgeStoreDataTransferTerminationMsg",
    [0x4b00] = "ReportIdentificationMsg",
    [0x4b01] = "ReportConfigurationMsg",
    [0x4b02] = "ReportSubsystemListAckMsg",
    [0x4b03] = "ReportServicesAckMsg",
    [0x4d00] = "ReportPayloadInterfaceMessageAckMsg",
    [0x4d01] = "ReportPayloadDataElementAckMsg",
    [0x4e00] = "ReportSpoolingPreferenceMsg",
    [0x4e01] = "ReportMissionStatusMsg",
    [0x6000] = "ReportChassisFilteredOdometryAckMsg",
    [0x6001] = "ReportChassisRawOdometryMsg",
    [0x6002] = "ReportChassisMotorEncodersAckMsg",
    [0x6003] = "ReportChassisMotorTemperaturesAckMsg",
    [0x6004] = "ReportChassisMotorVoltagesAckMsg",
    [0x6005] = "ReportChassisMotorCurrentsAckMsg",
    [0x6006] = "ReportChassisRuntimeHoursMsg",
    [0x6007] = "ReportChassisUtmMsg",
    [0xa002] = "ReportEodGripperResolvedMotionVelocityMsg",
    [0xa003] = "ReportEodHeadResolvedMotionVelocityMsg",
    [0xa004] = "ReportEodMotorVoltagesMsg",
    [0xa005] = "ReportEodMotorCurrentsMsg",
    [0xa006] = "ReportEodMotorTemperaturesMsg",
    [0xa007] = "ReportCollisionsAckMsg",
    [0xd002] = "SetPowerControlMsg",
    [0xd003] = "SetPoseMsg",
    [0xd004] = "QueryBatteryStatusAckMsg",
    [0xd005] = "QueryBatteryAuxStatusMsg",
    [0xd006] = "SetRenderUselessAckMsg",
    [0xd007] = "ResetDeviceReferenceAckMsg",
    [0xd009] = "SetPayloadIdentificationMsg",
    [0xd00a] = "SetIlluminatorIntensityMsg",
    [0xd00d] = "SetAnticollisionMsg",
    [0xd00e] = "SetLatchControlMsg",
    [0xd00f] = "SetAudioControlAckMsg",
    [0xd014] = "SetSoftwareUpdateAckMsg",
    [0xd019] = "SetRadioCredentialsAckMsg",
    [0xd020] = "SetRadioPresetAckMsg",
    [0xd026] = "SetCenterRobotDeviceAckMsg",
    [0xd027] = "SetTrackedVelocityAckMsg",
    [0xd028] = "SetFiberModeAckMsg",
    [0xd029] = "SetFiberFeedAckMsg",
    [0xd02a] = "SetFiberLengthMsg",
    [0xd02b] = "SetTurretPolicyMsg",
    [0xd02c] = "SetAlarmAudibleAckMsg",
    [0xd02d] = "SetFiringCircuitMsg",
    [0xd02e] = "SetHeadingHoldMsg",
    [0xd02f] = "SetHomePositionMsg",
    [0xd030] = "SetRetroTraverseMsg",
    [0xd031] = "SetSelfRightMsg",
    [0xd039] = "ClearRadiacRateAckMsg",
    [0xd040] = "ClearRadiacDoseAckMsg",
    [0xd042] = "SetFirstDefenderCommandAckMsg",
    [0xd043] = "SetLcdModeMsg",
    [0xd044] = "SetLcdMuteMsg",
    [0xd045] = "SetLcdSensitivityAckMsg",
    [0xd047] = "SetHazmatAlarmAckMsg",
    [0xd049] = "ClearRadeyeAccumulatedDoseAckMsg",
    [0xd055] = "SetBehaviorEnabledMsg",
    [0xd056] = "SetJointDvrStateMsg",
    [0xd062] = "SetIoboxGpioMsg",
    [0xd072] = "SetCameraSelectionAckMsg",
    [0xd075] = "SetCameraControlValueAckMsg",
    [0xd201] = "SetTau320CameraControlMsg",
    [0xd202] = "SetDrsEoirCameraControlMsg",
    [0xd203] = "SetSonyZoomCameraControlAckMsg",
    [0xd204] = "SetSelectedCameraMsg",
    [0xd20a] = "SetSelectedCameraStreamMsg",
    [0xd500] = "SetFlCameraImageAckMsg",
    [0xd501] = "SetFlCameraZptAckMsg",
    [0xd503] = "SetFlSelectedCameraMsg",
    [0xd510] = "SetL3WtmLaserMsg",
    [0xd511] = "PressL3WtmMenuButtonMsg",
    [0xd512] = "PressL3WtmArrowButtonMsg",
    [0xd513] = "SetIdacBridleMsg",
    [0xd514] = "SetRe2CalibrationAckMsg",
    [0xd800] = "SetObserverModeAckMsg",
    [0xe001] = "QueryDiagnosticsMsg",
    [0xe002] = "QueryPowerControlAckMsg",
    [0xe009] = "QueryPayloadIdentificationAckMsg",
    [0xe00a] = "QueryIlluminatorIntensityAckMsg",
    [0xe00b] = "QueryMotorStatusAckMsg",
    [0xe00c] = "QuerySugvTelemMsg",
    [0xe00d] = "QueryAnticollisionAckMsg",
    [0xe00e] = "QueryLatchControlAckMsg",
    [0xe00f] = "QueryAudioControlAckMsg",
    [0xe010] = "QueryVersionInfoAckMsg",
    [0xe013] = "QueryGlobalPositionMsg",
    [0xe014] = "QuerySoftwareUpdateAckMsg",
    [0xe020] = "QueryRadioPresetAckMsg",
    [0xe023] = "QueryPlatformDiscoveryMsg",
    [0xe027] = "QueryTrackedVelocityMsg",
    [0xe028] = "QueryFiberModeMsg",
    [0xe029] = "QueryFiberFeedMsg",
    [0xe02c] = "QueryAlarmAudibleMsg",
    [0xe02e] = "QueryHeadingHoldMsg",
    [0xe030] = "QueryRetroTraverseMsg",
    [0xe031] = "QuerySelfRightAckMsg",
    [0xe033] = "QueryEnvironmentalDataAckMsg",
    [0xe034] = "QueryLocalizationAckMsg",
    [0xe070] = "QueryAvailableCamerasMsg",
    [0xe071] = "QueryCameraStreamsMsg",
    [0xe073] = "QueryAvailableCameraControlsAckMsg",
    [0xe074] = "QueryCameraControlLimitsMsg",
    [0xe075] = "QueryCameraControlValueAckMsg",
    [0xe204] = "QuerySelectedCameraSugvMsg",
    [0xe500] = "QueryFlCameraImageAckMsg",
    [0xe501] = "QueryFlCameraZptMsg",
    [0xe502] = "QueryFlPayloadsMsg",
    [0xe503] = "QueryFlSelectedCameraAckMsg",
    [0xe510] = "QueryL3WtmLaserMsg",
    [0xe800] = "QueryObserverModeMsg",
    [0xe900] = "RequestTimeOffsetMsg",
    [0xf001] = "ReportDiagnosticsMsg",
    [0xf002] = "ReportPowerControlAckMsg",
    [0xf003] = "ReportPoseAckMsg",
    [0xf004] = "ReportBatteryStatusMsg",
    [0xf005] = "ReportBatteryAuxStatusMsg",
    [0xf006] = "ReportRenderUselessMsg",
    [0xf007] = "ReportResetDeviceReferenceMsg",
    [0xf009] = "ReportPayloadIdentificationMsg",
    [0xf00a] = "ReportIlluminatorIntensityAckMsg",
    [0xf00b] = "ReportMotorStatusMsg",
    [0xf00c] = "ReportSugvTelemMsg",
    [0xf00d] = "ReportAnticollisionMsg",
    [0xf00e] = "ReportLatchControlAckMsg",
    [0xf00f] = "ReportAudioControlAckMsg",
    [0xf010] = "ReportVersionInfoAckMsg",
    [0xf013] = "ReportGlobalPositionMsg",
    [0xf014] = "ReportSoftwareUpdateAckMsg",
    [0xf015] = "ReportSoftwareUpdateDetailedAckMsg",
    [0xf020] = "ReportRadioPresetMsg",
    [0xf022] = "ReportPlatformIdMsg",
    [0xf023] = "ReportPlatformDiscoveryMsg",
    [0xf024] = "ReportEndEffectorPositionMsg",
    [0xf027] = "ReportTrackedVelocityMsg",
    [0xf028] = "ReportFiberModeMsg",
    [0xf029] = "ReportFiberFeedMsg",
    [0xf02b] = "ReportTurretPolicyMsg",
    [0xf02c] = "ReportAlarmAudibleMsg",
    [0xf02d] = "ReportFiringCircuitAckMsg",
    [0xf02e] = "ReportHeadingHoldMsg",
    [0xf030] = "ReportRetroTraverseAckMsg",
    [0xf031] = "ReportSelfRightMsg",
    [0xf033] = "ReportEnvironmentalDataMsg",
    [0xf034] = "ReportLocalizationMsg",
    [0xf035] = "ReportUapHealthAckMsg",
    [0xf038] = "ReportRadiacSensorReadingsAckMsg",
    [0xf040] = "ReportMultiraeDataAckMsg",
    [0xf041] = "ReportLcdSensorReadingsAckMsg",
    [0xf042] = "ReportFirstDefenderResultsAckMsg",
    [0xf043] = "ReportFirstDefenderStatusAckMsg",
    [0xf044] = "ReportFirstDefenderStateAckMsg",
    [0xf045] = "ReportFidoStatusMsg",
    [0xf046] = "ReportFidoQuenchMsg",
    [0xf047] = "ReportHazmatAlarmAckMsg",
    [0xf048] = "ReportDragerDataMsg",
    [0xf049] = "ReportRadeyeDataAckMsg",
    [0xf04a] = "ReportWrm2DosimeterReadingsAckMsg",
    [0xf04b] = "ReportWrm2AmpDrmReadingsMsg",
    [0xf04c] = "ReportWrm2RdsReadingsMsg",
    [0xf04d] = "ReportWrm2BaseStationStatusMsg",
    [0xf055] = "ReportBehaviorEnabledAckMsg",
    [0xf056] = "ReportJointDvrStateAckMsg",
    [0xf060] = "ReportWarriorPayloadsAckMsg",
    [0xf062] = "ReportIoboxGpioAckMsg",
    [0xf070] = "ReportAvailableCamerasMsg",
    [0xf071] = "ReportCameraStreamsMsg",
    [0xf072] = "ReportCameraSelectionAckMsg",
    [0xf073] = "ReportAvailableCameraControlsAckMsg",
    [0xf074] = "ReportCameraControlLimitsAckMsg",
    [0xf075] = "ReportCameraControlValueAckMsg",
    [0xf201] = "ReportTau320CameraControlAckMsg",
    [0xf202] = "ReportDrsEoirCameraControlMsg",
    [0xf203] = "ReportSonyZoomCameraControlAckMsg",
    [0xf204] = "ReportSelectedCameraSugvMsg",
    [0xf20a] = "ReportSelectedCameraStreamAckMsg",
    [0xf500] = "ReportFlCameraImageMsg",
    [0xf501] = "ReportFlCameraZptAckMsg",
    [0xf502] = "ReportFlPayloadsMsg",
    [0xf503] = "ReportFlSelectedCameraAckMsg",
    [0xf510] = "ReportL3WtmLaserAckMsg",
    [0xf800] = "ReportObserverModeAckMsg",
    [0xf900] = "ReportDiscoveryAckMsg",
    [0xf901] = "ReportTimeOffsetAckMsg",
    [0xf902] = "ReportMessagesReceivedMsg",
    [0xffff] = "ReportPackbotPayloadsMsg",
}

local f_array = {}
local function register_field(f)
    f_array[#f_array + 1] = f
    return f
end

local pf = {}

-- Header Fields
pf.properties = register_field(ProtoField.uint16("packbot_jaus.properties", "Message Properties", base.HEX))
pf.prop_version = register_field(ProtoField.uint16("packbot_jaus.version", "Version", base.DEC, nil, 0x3F00))
pf.prop_exp = register_field(ProtoField.uint16("packbot_jaus.experimental", "Experimental", base.DEC, nil, 0x0080))
pf.prop_sc = register_field(ProtoField.uint16("packbot_jaus.service_conn", "Service Connection", base.DEC, nil, 0x0040))
pf.prop_ack = register_field(ProtoField.uint16("packbot_jaus.ack_nak", "Ack/Nak", base.DEC, nil, 0x0030))
pf.prop_prio = register_field(ProtoField.uint16("packbot_jaus.priority", "Priority", base.DEC, nil, 0x000F))

pf.cmd_code = register_field(ProtoField.uint16("packbot_jaus.cmd_code", "Command Code", base.HEX, command_codes))
pf.dest_inst = register_field(ProtoField.uint8("packbot_jaus.dest_inst", "Dest Instance", base.DEC))
pf.dest_comp = register_field(ProtoField.uint8("packbot_jaus.dest_comp", "Dest Component", base.DEC))
pf.dest_node = register_field(ProtoField.uint8("packbot_jaus.dest_node", "Dest Node", base.DEC))
pf.dest_sub = register_field(ProtoField.uint8("packbot_jaus.dest_sub", "Dest Subsystem", base.DEC))
pf.src_inst = register_field(ProtoField.uint8("packbot_jaus.src_inst", "Src Instance", base.DEC))
pf.src_comp = register_field(ProtoField.uint8("packbot_jaus.src_comp", "Src Component", base.DEC))
pf.src_node = register_field(ProtoField.uint8("packbot_jaus.src_node", "Src Node", base.DEC))
pf.src_sub = register_field(ProtoField.uint8("packbot_jaus.src_sub", "Src Subsystem", base.DEC))
pf.data_control = register_field(ProtoField.uint16("packbot_jaus.data_control", "Data Control", base.HEX))
pf.dc_flag = register_field(ProtoField.uint16("packbot_jaus.data_flag", "Data Flag", base.HEX, nil, 0xF000))
pf.dc_size = register_field(ProtoField.uint16("packbot_jaus.data_size", "Data Size", base.DEC, nil, 0x0FFF))
pf.seq_no = register_field(ProtoField.uint16("packbot_jaus.seq_no", "Sequence Number", base.DEC))
pf.payload_raw = register_field(ProtoField.bytes("packbot_jaus.payload_raw", "Raw Payload Data"))

-- Payload Fields
pf.p_abort_int32 = register_field(ProtoField.int32("packbot_jaus.p.abort", "abort (Int32)", base.DEC))
pf.p_accum_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.accum_dose", "accum_dose (Float32)", base.DEC))
pf.p_accumulated_dose_int32 = register_field(ProtoField.int32("packbot_jaus.p.accumulated_dose", "accumulated_dose (Int32)", base.DEC))
pf.p_address_size_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.address_size", "address_size (Uint8)", base.DEC))
pf.p_agent_1_bar_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_1_bar", "agent_1_bar (Float32)", base.DEC))
pf.p_agent_1_conc_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_1_conc", "agent_1_conc (Float32)", base.DEC))
pf.p_agent_1_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_1_dose", "agent_1_dose (Float32)", base.DEC))
pf.p_agent_1_id_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_1_id", "agent_1_id (Float32)", base.DEC))
pf.p_agent_1_peak_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_1_peak", "agent_1_peak (Float32)", base.DEC))
pf.p_agent_2_bar_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_2_bar", "agent_2_bar (Float32)", base.DEC))
pf.p_agent_2_conc_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_2_conc", "agent_2_conc (Float32)", base.DEC))
pf.p_agent_2_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_2_dose", "agent_2_dose (Float32)", base.DEC))
pf.p_agent_2_id_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_2_id", "agent_2_id (Float32)", base.DEC))
pf.p_agent_2_peak_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_2_peak", "agent_2_peak (Float32)", base.DEC))
pf.p_agent_3_bar_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_3_bar", "agent_3_bar (Float32)", base.DEC))
pf.p_agent_3_conc_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_3_conc", "agent_3_conc (Float32)", base.DEC))
pf.p_agent_3_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_3_dose", "agent_3_dose (Float32)", base.DEC))
pf.p_agent_3_id_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_3_id", "agent_3_id (Float32)", base.DEC))
pf.p_agent_3_peak_float32 = register_field(ProtoField.float("packbot_jaus.p.agent_3_peak", "agent_3_peak (Float32)", base.DEC))
pf.p_alarm_mute_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.alarm_mute", "alarm_mute (Uint8)", base.DEC))
pf.p_append_flag_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.append_flag", "append_flag (Uint8)", base.DEC))
pf.p_audible_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.audible", "audible (Uint8)", base.DEC))
pf.p_audible_volume_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.audible_volume", "audible_volume (Uint8)", base.DEC))
pf.p_audio_control_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.audio_control", "audio_control (Uint16)", base.DEC))
pf.p_audio_format_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.audio_format", "audio_format (Uint8)", base.DEC))
pf.p_audio_format2_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.audio_format2", "audio_format2 (Uint8)", base.DEC))
pf.p_authority_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.authority", "authority (Uint8)", base.DEC))
pf.p_authority_code_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.authority_code", "authority_code (Uint8)", base.DEC))
pf.p_availability_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.availability", "availability (Uint8)", base.DEC))
pf.p_batt_volt_float32 = register_field(ProtoField.float("packbot_jaus.p.batt_volt", "batt_volt (Float32)", base.DEC))
pf.p_battery_int32 = register_field(ProtoField.int32("packbot_jaus.p.battery", "battery (Int32)", base.DEC))
pf.p_battery_level_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.battery_level", "battery_level (Uint8)", base.DEC))
pf.p_battery_low_warn_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.battery_low_warn", "battery_low_warn (Uint8)", base.DEC))
pf.p_beta_accum_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.beta_accum_dose", "beta_accum_dose (Float32)", base.DEC))
pf.p_beta_dose_rate_float32 = register_field(ProtoField.float("packbot_jaus.p.beta_dose_rate", "beta_dose_rate (Float32)", base.DEC))
pf.p_body_altitude_float32 = register_field(ProtoField.float("packbot_jaus.p.body_altitude", "body_altitude (Float32)", base.DEC))
pf.p_body_azimuth_float32 = register_field(ProtoField.float("packbot_jaus.p.body_azimuth", "body_azimuth (Float32)", base.DEC))
pf.p_body_latitude_float64 = register_field(ProtoField.double("packbot_jaus.p.body_latitude", "body_latitude (Float64)", base.DEC))
pf.p_body_longitude_float64 = register_field(ProtoField.double("packbot_jaus.p.body_longitude", "body_longitude (Float64)", base.DEC))
pf.p_body_pitch_float32 = register_field(ProtoField.float("packbot_jaus.p.body_pitch", "body_pitch (Float32)", base.DEC))
pf.p_body_roll_float32 = register_field(ProtoField.float("packbot_jaus.p.body_roll", "body_roll (Float32)", base.DEC))
pf.p_brightness_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.brightness", "brightness (Uint8)", base.DEC))
pf.p_camera_bit_mask_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.camera_bit_mask", "camera_bit_mask (Uint32)", base.DEC))
pf.p_camera_count_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.camera_count", "camera_count (Uint8)", base.DEC))
pf.p_camera_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.camera_id", "camera_id (Uint8)", base.DEC))
pf.p_cancel_int32 = register_field(ProtoField.int32("packbot_jaus.p.cancel", "cancel (Int32)", base.DEC))
pf.p_cap_range_warn_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.cap_range_warn", "cap_range_warn (Uint8)", base.DEC))
pf.p_clip_a2d_fail_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.clip_a2d_fail", "clip_a2d_fail (Uint8)", base.DEC))
pf.p_closed_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.closed", "closed (Uint8)", base.DEC))
pf.p_command_int16 = register_field(ProtoField.int16("packbot_jaus.p.command", "command (Int16)", base.DEC))
pf.p_command_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.command", "command (Uint8)", base.DEC))
pf.p_command_code_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.command_code", "command_code (Uint16)", base.DEC))
pf.p_complete_int32 = register_field(ProtoField.int32("packbot_jaus.p.complete", "complete (Int32)", base.DEC))
pf.p_component_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.component_id", "component_id (Uint8)", base.DEC))
pf.p_compression_rate_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.compression_rate", "compression_rate (Uint16)", base.DEC))
pf.p_confidence_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.confidence", "confidence (Uint8)", base.DEC))
pf.p_configuration_flags_2_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.configuration_flags_2", "configuration_flags_2 (Uint8)", base.DEC))
pf.p_control_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.control_id", "control_id (Uint8)", base.DEC))
pf.p_control_value_float32 = register_field(ProtoField.float("packbot_jaus.p.control_value", "control_value (Float32)", base.DEC))
pf.p_coordinate_system_definition_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.coordinate_system_definition", "coordinate_system_definition (Uint8)", base.DEC))
pf.p_count_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.count", "count (Uint8)", base.DEC))
pf.p_counts_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.counts", "counts (Uint8)", base.DEC))
pf.p_current_step_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.current_step", "current_step (Uint8)", base.DEC))
pf.p_data_link_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.data_link_id", "data_link_id (Uint8)", base.DEC))
pf.p_data_link_state_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.data_link_state", "data_link_state (Uint8)", base.DEC))
pf.p_date_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.date", "date (Uint16)", base.DEC))
pf.p_date_time_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.date_time", "date_time (Uint32)", base.DEC))
pf.p_device_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.device", "device (Uint8)", base.DEC))
pf.p_device_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.device_id", "device_id (Uint8)", base.DEC))
pf.p_distance_x_float32 = register_field(ProtoField.float("packbot_jaus.p.distance_x", "distance_x (Float32)", base.DEC))
pf.p_distance_y_float32 = register_field(ProtoField.float("packbot_jaus.p.distance_y", "distance_y (Float32)", base.DEC))
pf.p_distance_z_float32 = register_field(ProtoField.float("packbot_jaus.p.distance_z", "distance_z (Float32)", base.DEC))
pf.p_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.dose", "dose (Float32)", base.DEC))
pf.p_dose_alarm_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.dose_alarm", "dose_alarm (Uint8)", base.DEC))
pf.p_dose_limit_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.dose_limit", "dose_limit (Uint8)", base.DEC))
pf.p_dose_rate_float32 = register_field(ProtoField.float("packbot_jaus.p.dose_rate", "dose_rate (Float32)", base.DEC))
pf.p_dose_rate_int32 = register_field(ProtoField.int32("packbot_jaus.p.dose_rate", "dose_rate (Int32)", base.DEC))
pf.p_elbow1Motor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.elbow1Motor_a", "elbow1Motor_a (Float32)", base.DEC))
pf.p_elbow1Temp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.elbow1Temp_c", "elbow1Temp_c (Float32)", base.DEC))
pf.p_elbow2Motor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.elbow2Motor_a", "elbow2Motor_a (Float32)", base.DEC))
pf.p_elbow2Temp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.elbow2Temp_c", "elbow2Temp_c (Float32)", base.DEC))
pf.p_emergency_code_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.emergency_code", "emergency_code (Uint16)", base.DEC))
pf.p_enable_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.enable", "enable (Uint8)", base.DEC))
pf.p_enabled_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.enabled", "enabled (Uint8)", base.DEC))
pf.p_error_int32 = register_field(ProtoField.int32("packbot_jaus.p.error", "error (Int32)", base.DEC))
pf.p_event_boundary_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.event_boundary", "event_boundary (Uint8)", base.DEC))
pf.p_event_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.event_id", "event_id (Uint8)", base.DEC))
pf.p_event_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.event_type", "event_type (Uint8)", base.DEC))
pf.p_exposure_int16 = register_field(ProtoField.int16("packbot_jaus.p.exposure", "exposure (Int16)", base.DEC))
pf.p_exposure_mode_int32 = register_field(ProtoField.int32("packbot_jaus.p.exposure_mode", "exposure_mode (Int32)", base.DEC))
pf.p_exposure_mode_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.exposure_mode", "exposure_mode (Uint8)", base.DEC))
pf.p_extended_status_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.extended_status", "extended_status (Uint8)", base.DEC))
pf.p_extended_status_1_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.extended_status_1", "extended_status_1 (Uint8)", base.DEC))
pf.p_fault_flags_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.fault_flags", "fault_flags (Uint16)", base.DEC))
pf.p_feature_class_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.feature_class", "feature_class (Uint16)", base.DEC))
pf.p_fiber_feed_float32 = register_field(ProtoField.float("packbot_jaus.p.fiber_feed", "fiber_feed (Float32)", base.DEC))
pf.p_fiber_length_float32 = register_field(ProtoField.float("packbot_jaus.p.fiber_length", "fiber_length (Float32)", base.DEC))
pf.p_file_fail_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.file_fail", "file_fail (Uint8)", base.DEC))
pf.p_flipperMotor_c_float32 = register_field(ProtoField.float("packbot_jaus.p.flipperMotor_c", "flipperMotor_c (Float32)", base.DEC))
pf.p_flipper_a_float32 = register_field(ProtoField.float("packbot_jaus.p.flipper_a", "flipper_a (Float32)", base.DEC))
pf.p_flipper_v_float32 = register_field(ProtoField.float("packbot_jaus.p.flipper_v", "flipper_v (Float32)", base.DEC))
pf.p_florescence_int32 = register_field(ProtoField.int32("packbot_jaus.p.florescence", "florescence (Int32)", base.DEC))
pf.p_focus_int32 = register_field(ProtoField.int32("packbot_jaus.p.focus", "focus (Int32)", base.DEC))
pf.p_focus_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.focus", "focus (Uint8)", base.DEC))
pf.p_focus_mode_int32 = register_field(ProtoField.int32("packbot_jaus.p.focus_mode", "focus_mode (Int32)", base.DEC))
pf.p_focus_mode_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.focus_mode", "focus_mode (Uint8)", base.DEC))
pf.p_format_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.format", "format (Uint8)", base.DEC))
pf.p_format_option_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.format_option", "format_option (Uint32)", base.DEC))
pf.p_frame_rate_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.frame_rate", "frame_rate (Uint16)", base.DEC))
pf.p_frame_rate_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.frame_rate", "frame_rate (Uint8)", base.DEC))
pf.p_full_spool_radius_float32 = register_field(ProtoField.float("packbot_jaus.p.full_spool_radius", "full_spool_radius (Float32)", base.DEC))
pf.p_g_agent_float32 = register_field(ProtoField.float("packbot_jaus.p.g_agent", "g_agent (Float32)", base.DEC))
pf.p_g_bar_float32 = register_field(ProtoField.float("packbot_jaus.p.g_bar", "g_bar (Float32)", base.DEC))
pf.p_g_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.g_dose", "g_dose (Float32)", base.DEC))
pf.p_g_dose_type_float32 = register_field(ProtoField.float("packbot_jaus.p.g_dose_type", "g_dose_type (Float32)", base.DEC))
pf.p_gain_int32 = register_field(ProtoField.int32("packbot_jaus.p.gain", "gain (Int32)", base.DEC))
pf.p_gain_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.gain", "gain (Uint8)", base.DEC))
pf.p_gain_level_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.gain_level", "gain_level (Uint8)", base.DEC))
pf.p_gamma_accum_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.gamma_accum_dose", "gamma_accum_dose (Float32)", base.DEC))
pf.p_gamma_dose_1_float32 = register_field(ProtoField.float("packbot_jaus.p.gamma_dose_1", "gamma_dose_1 (Float32)", base.DEC))
pf.p_gamma_dose_2_float32 = register_field(ProtoField.float("packbot_jaus.p.gamma_dose_2", "gamma_dose_2 (Float32)", base.DEC))
pf.p_gamma_dose_rate_float32 = register_field(ProtoField.float("packbot_jaus.p.gamma_dose_rate", "gamma_dose_rate (Float32)", base.DEC))
pf.p_gamma_dose_rate_1_float32 = register_field(ProtoField.float("packbot_jaus.p.gamma_dose_rate_1", "gamma_dose_rate_1 (Float32)", base.DEC))
pf.p_gamma_dose_rate_2_float32 = register_field(ProtoField.float("packbot_jaus.p.gamma_dose_rate_2", "gamma_dose_rate_2 (Float32)", base.DEC))
pf.p_gear_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.gear", "gear (Uint8)", base.DEC))
pf.p_global_theta_float32 = register_field(ProtoField.float("packbot_jaus.p.global_theta", "global_theta (Float32)", base.DEC))
pf.p_global_x_float32 = register_field(ProtoField.float("packbot_jaus.p.global_x", "global_x (Float32)", base.DEC))
pf.p_global_x_std_dev_float32 = register_field(ProtoField.float("packbot_jaus.p.global_x_std_dev", "global_x_std_dev (Float32)", base.DEC))
pf.p_global_y_float32 = register_field(ProtoField.float("packbot_jaus.p.global_y", "global_y (Float32)", base.DEC))
pf.p_global_y_std_dev_float32 = register_field(ProtoField.float("packbot_jaus.p.global_y_std_dev", "global_y_std_dev (Float32)", base.DEC))
pf.p_good_init_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.good_init", "good_init (Uint8)", base.DEC))
pf.p_gps_hdop_float32 = register_field(ProtoField.float("packbot_jaus.p.gps_hdop", "gps_hdop (Float32)", base.DEC))
pf.p_gps_num_sv_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.gps_num_sv", "gps_num_sv (Uint8)", base.DEC))
pf.p_gps_time_valid_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.gps_time_valid", "gps_time_valid (Uint8)", base.DEC))
pf.p_gps_timestamp_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.gps_timestamp", "gps_timestamp (Uint32)", base.DEC))
pf.p_gripX_m_s_float32 = register_field(ProtoField.float("packbot_jaus.p.gripX_m_s", "gripX_m_s (Float32)", base.DEC))
pf.p_gripY_m_s_float32 = register_field(ProtoField.float("packbot_jaus.p.gripY_m_s", "gripY_m_s (Float32)", base.DEC))
pf.p_gripZ_m_s_float32 = register_field(ProtoField.float("packbot_jaus.p.gripZ_m_s", "gripZ_m_s (Float32)", base.DEC))
pf.p_gripperMotor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.gripperMotor_a", "gripperMotor_a (Float32)", base.DEC))
pf.p_gripperTemp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.gripperTemp_c", "gripperTemp_c (Float32)", base.DEC))
pf.p_h_agent_float32 = register_field(ProtoField.float("packbot_jaus.p.h_agent", "h_agent (Float32)", base.DEC))
pf.p_h_bar_float32 = register_field(ProtoField.float("packbot_jaus.p.h_bar", "h_bar (Float32)", base.DEC))
pf.p_h_dose_float32 = register_field(ProtoField.float("packbot_jaus.p.h_dose", "h_dose (Float32)", base.DEC))
pf.p_h_dose_type_float32 = register_field(ProtoField.float("packbot_jaus.p.h_dose_type", "h_dose_type (Float32)", base.DEC))
pf.p_headX_m_s_float32 = register_field(ProtoField.float("packbot_jaus.p.headX_m_s", "headX_m_s (Float32)", base.DEC))
pf.p_headY_m_s_float32 = register_field(ProtoField.float("packbot_jaus.p.headY_m_s", "headY_m_s (Float32)", base.DEC))
pf.p_headZ_m_s_float32 = register_field(ProtoField.float("packbot_jaus.p.headZ_m_s", "headZ_m_s (Float32)", base.DEC))
pf.p_head_azimuth_float32 = register_field(ProtoField.float("packbot_jaus.p.head_azimuth", "head_azimuth (Float32)", base.DEC))
pf.p_heading_dev_float32 = register_field(ProtoField.float("packbot_jaus.p.heading_dev", "heading_dev (Float32)", base.DEC))
pf.p_health_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.health", "health (Uint8)", base.DEC))
pf.p_horizontal_resolution_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.horizontal_resolution", "horizontal_resolution (Uint16)", base.DEC))
pf.p_humidity_float32 = register_field(ProtoField.float("packbot_jaus.p.humidity", "humidity (Float32)", base.DEC))
pf.p_icr_mode_int32 = register_field(ProtoField.int32("packbot_jaus.p.icr_mode", "icr_mode (Int32)", base.DEC))
pf.p_icr_mode_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.icr_mode", "icr_mode (Uint8)", base.DEC))
pf.p_image_format_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.image_format", "image_format (Uint8)", base.DEC))
pf.p_image_format2_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.image_format2", "image_format2 (Uint8)", base.DEC))
pf.p_image_format3_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.image_format3", "image_format3 (Uint8)", base.DEC))
pf.p_image_format4_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.image_format4", "image_format4 (Uint8)", base.DEC))
pf.p_imagery_control_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.imagery_control", "imagery_control (Uint16)", base.DEC))
pf.p_inlet_temp_warn_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.inlet_temp_warn", "inlet_temp_warn (Uint8)", base.DEC))
pf.p_instance_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.instance_id", "instance_id (Uint8)", base.DEC))
pf.p_instrument_errors_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.instrument_errors", "instrument_errors (Uint32)", base.DEC))
pf.p_instrument_notices_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.instrument_notices", "instrument_notices (Uint32)", base.DEC))
pf.p_instrument_status_int32 = register_field(ProtoField.int32("packbot_jaus.p.instrument_status", "instrument_status (Int32)", base.DEC))
pf.p_intensity_int16 = register_field(ProtoField.int16("packbot_jaus.p.intensity", "intensity (Int16)", base.DEC))
pf.p_inversion_state_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.inversion_state", "inversion_state (Uint8)", base.DEC))
pf.p_latch_command_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.latch_command", "latch_command (Uint8)", base.DEC))
pf.p_latch_state_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.latch_state", "latch_state (Uint8)", base.DEC))
pf.p_leak_sensor_left_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.leak_sensor_left", "leak_sensor_left (Uint8)", base.DEC))
pf.p_leak_sensor_right_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.leak_sensor_right", "leak_sensor_right (Uint8)", base.DEC))
pf.p_led_fail_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.led_fail", "led_fail (Uint8)", base.DEC))
pf.p_leftEncOdom_m_float32 = register_field(ProtoField.float("packbot_jaus.p.leftEncOdom_m", "leftEncOdom_m (Float32)", base.DEC))
pf.p_leftMotorAmp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.leftMotorAmp_c", "leftMotorAmp_c (Float32)", base.DEC))
pf.p_leftMotorEnc_float32 = register_field(ProtoField.float("packbot_jaus.p.leftMotorEnc", "leftMotorEnc (Float32)", base.DEC))
pf.p_leftMotor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.leftMotor_a", "leftMotor_a (Float32)", base.DEC))
pf.p_leftMotor_c_float32 = register_field(ProtoField.float("packbot_jaus.p.leftMotor_c", "leftMotor_c (Float32)", base.DEC))
pf.p_leftPiltMotor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.leftPiltMotor_a", "leftPiltMotor_a (Float32)", base.DEC))
pf.p_leftPiltTemp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.leftPiltTemp_c", "leftPiltTemp_c (Float32)", base.DEC))
pf.p_legacy_arch_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.legacy_arch", "legacy_arch (Uint8)", base.DEC))
pf.p_limit0_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.limit0", "limit0 (Uint8)", base.DEC))
pf.p_limit1_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.limit1", "limit1 (Uint8)", base.DEC))
pf.p_limit_data_field_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.limit_data_field", "limit_data_field (Uint8)", base.DEC))
pf.p_link1_v_float32 = register_field(ProtoField.float("packbot_jaus.p.link1_v", "link1_v (Float32)", base.DEC))
pf.p_link2_v_float32 = register_field(ProtoField.float("packbot_jaus.p.link2_v", "link2_v (Float32)", base.DEC))
pf.p_local_request_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.local_request_id", "local_request_id (Uint8)", base.DEC))
pf.p_local_theta_float32 = register_field(ProtoField.float("packbot_jaus.p.local_theta", "local_theta (Float32)", base.DEC))
pf.p_local_x_float32 = register_field(ProtoField.float("packbot_jaus.p.local_x", "local_x (Float32)", base.DEC))
pf.p_local_y_float32 = register_field(ProtoField.float("packbot_jaus.p.local_y", "local_y (Float32)", base.DEC))
pf.p_low_battery_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.low_battery", "low_battery (Uint8)", base.DEC))
pf.p_lower_limit_data_field_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.lower_limit_data_field_type", "lower_limit_data_field_type (Uint8)", base.DEC))
pf.p_main_propulsion_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.main_propulsion", "main_propulsion (Uint8)", base.DEC))
pf.p_major_fault_flags_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.major_fault_flags", "major_fault_flags (Uint16)", base.DEC))
pf.p_max_float32 = register_field(ProtoField.float("packbot_jaus.p.max", "max (Float32)", base.DEC))
pf.p_max_frame_rate_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.max_frame_rate", "max_frame_rate (Uint16)", base.DEC))
pf.p_max_horizontal_resolution_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.max_horizontal_resolution", "max_horizontal_resolution (Uint16)", base.DEC))
pf.p_max_shutter_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.max_shutter", "max_shutter (Uint16)", base.DEC))
pf.p_max_vertical_resolution_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.max_vertical_resolution", "max_vertical_resolution (Uint16)", base.DEC))
pf.p_mcast_addr_size_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.mcast_addr_size", "mcast_addr_size (Uint8)", base.DEC))
pf.p_message_code_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.message_code", "message_code (Uint16)", base.DEC))
pf.p_message_properties_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.message_properties", "message_properties (Uint8)", base.DEC))
pf.p_message_size_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.message_size", "message_size (Uint32)", base.DEC))
pf.p_metadata_options_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.metadata_options", "metadata_options (Uint8)", base.DEC))
pf.p_microphone_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.microphone", "microphone (Uint32)", base.DEC))
pf.p_min_float32 = register_field(ProtoField.float("packbot_jaus.p.min", "min (Float32)", base.DEC))
pf.p_min_frame_rate_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.min_frame_rate", "min_frame_rate (Uint16)", base.DEC))
pf.p_min_horizontal_resolution_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.min_horizontal_resolution", "min_horizontal_resolution (Uint16)", base.DEC))
pf.p_min_shutter_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.min_shutter", "min_shutter (Uint16)", base.DEC))
pf.p_min_vertical_resolution_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.min_vertical_resolution", "min_vertical_resolution (Uint16)", base.DEC))
pf.p_mission_id_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.mission_id", "mission_id (Uint16)", base.DEC))
pf.p_mixture_total_float32 = register_field(ProtoField.float("packbot_jaus.p.mixture_total", "mixture_total (Float32)", base.DEC))
pf.p_mode_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.mode", "mode (Uint8)", base.DEC))
pf.p_mode_indicator_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.mode_indicator", "mode_indicator (Uint8)", base.DEC))
pf.p_mol_strength_int32 = register_field(ProtoField.int32("packbot_jaus.p.mol_strength", "mol_strength (Int32)", base.DEC))
pf.p_monitor_status_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.monitor_status", "monitor_status (Uint8)", base.DEC))
pf.p_motor_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.motor_id", "motor_id (Uint8)", base.DEC))
pf.p_mute_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.mute", "mute (Uint8)", base.DEC))
pf.p_neutron_counts_int32 = register_field(ProtoField.int32("packbot_jaus.p.neutron_counts", "neutron_counts (Int32)", base.DEC))
pf.p_node_count_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.node_count", "node_count (Uint8)", base.DEC))
pf.p_node_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.node_id", "node_id (Uint8)", base.DEC))
pf.p_numCollisions_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.numCollisions", "numCollisions (Uint8)", base.DEC))
pf.p_num_accessory_ports_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_accessory_ports", "num_accessory_ports (Uint8)", base.DEC))
pf.p_num_accounts_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_accounts", "num_accounts (Uint8)", base.DEC))
pf.p_num_batteries_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_batteries", "num_batteries (Uint8)", base.DEC))
pf.p_num_boxes_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_boxes", "num_boxes (Uint8)", base.DEC))
pf.p_num_cameras_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_cameras", "num_cameras (Uint8)", base.DEC))
pf.p_num_components_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_components", "num_components (Uint8)", base.DEC))
pf.p_num_controls_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_controls", "num_controls (Uint8)", base.DEC))
pf.p_num_devices_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_devices", "num_devices (Uint8)", base.DEC))
pf.p_num_illuminators_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_illuminators", "num_illuminators (Uint8)", base.DEC))
pf.p_num_items_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_items", "num_items (Uint8)", base.DEC))
pf.p_num_joints_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_joints", "num_joints (Uint8)", base.DEC))
pf.p_num_motor_reports_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_motor_reports", "num_motor_reports (Uint8)", base.DEC))
pf.p_num_of_poses_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_of_poses", "num_of_poses (Uint8)", base.DEC))
pf.p_num_payloads_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_payloads", "num_payloads (Uint8)", base.DEC))
pf.p_num_selections_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_selections", "num_selections (Uint8)", base.DEC))
pf.p_num_sensors_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_sensors", "num_sensors (Uint8)", base.DEC))
pf.p_num_streams_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_streams", "num_streams (Uint8)", base.DEC))
pf.p_num_values_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_values", "num_values (Uint8)", base.DEC))
pf.p_num_version_reports_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.num_version_reports", "num_version_reports (Uint8)", base.DEC))
pf.p_number_information_interfaces_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.number_information_interfaces", "number_information_interfaces (Uint8)", base.DEC))
pf.p_number_of_command_interfaces_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.number_of_command_interfaces", "number_of_command_interfaces (Uint8)", base.DEC))
pf.p_number_of_messages_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.number_of_messages", "number_of_messages (Uint16)", base.DEC))
pf.p_number_of_object_ids_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.number_of_object_ids", "number_of_object_ids (Uint16)", base.DEC))
pf.p_number_of_objects_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.number_of_objects", "number_of_objects (Uint16)", base.DEC))
pf.p_number_of_poses_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.number_of_poses", "number_of_poses (Uint8)", base.DEC))
pf.p_number_of_string_characters_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.number_of_string_characters", "number_of_string_characters (Uint16)", base.DEC))
pf.p_object_id_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.object_id", "object_id (Uint16)", base.DEC))
pf.p_object_id_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.object_id", "object_id (Uint32)", base.DEC))
pf.p_odomDistance_m_float32 = register_field(ProtoField.float("packbot_jaus.p.odomDistance_m", "odomDistance_m (Float32)", base.DEC))
pf.p_odomTheta_rad_float32 = register_field(ProtoField.float("packbot_jaus.p.odomTheta_rad", "odomTheta_rad (Float32)", base.DEC))
pf.p_odomX_m_float32 = register_field(ProtoField.float("packbot_jaus.p.odomX_m", "odomX_m (Float32)", base.DEC))
pf.p_odomY_m_float32 = register_field(ProtoField.float("packbot_jaus.p.odomY_m", "odomY_m (Float32)", base.DEC))
pf.p_odometer_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.odometer", "odometer (Uint32)", base.DEC))
pf.p_one_a2d_count_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.one_a2d_count", "one_a2d_count (Uint32)", base.DEC))
pf.p_one_quench_float32 = register_field(ProtoField.float("packbot_jaus.p.one_quench", "one_quench (Float32)", base.DEC))
pf.p_operating_mode_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.operating_mode", "operating_mode (Uint16)", base.DEC))
pf.p_pan_float32 = register_field(ProtoField.float("packbot_jaus.p.pan", "pan (Float32)", base.DEC))
pf.p_parking_brake_and_horn_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.parking_brake_and_horn", "parking_brake_and_horn (Uint8)", base.DEC))
pf.p_path_segment_count_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.path_segment_count", "path_segment_count (Uint16)", base.DEC))
pf.p_path_segment_number_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.path_segment_number", "path_segment_number (Uint16)", base.DEC))
pf.p_payload0_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload0", "payload0 (Uint8)", base.DEC))
pf.p_payload1_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload1", "payload1 (Uint8)", base.DEC))
pf.p_payload2_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload2", "payload2 (Uint8)", base.DEC))
pf.p_payload3_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload3", "payload3 (Uint8)", base.DEC))
pf.p_payload4_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload4", "payload4 (Uint8)", base.DEC))
pf.p_payload5_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload5", "payload5 (Uint8)", base.DEC))
pf.p_payload6_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload6", "payload6 (Uint8)", base.DEC))
pf.p_payload7_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload7", "payload7 (Uint8)", base.DEC))
pf.p_payload_id_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.payload_id", "payload_id (Uint32)", base.DEC))
pf.p_payload_length_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.payload_length", "payload_length (Uint8)", base.DEC))
pf.p_pc_ip_addr_int32 = register_field(ProtoField.int32("packbot_jaus.p.pc_ip_addr", "pc_ip_addr (Int32)", base.DEC))
pf.p_perform_ffc_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.perform_ffc", "perform_ffc (Uint8)", base.DEC))
pf.p_polarity_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.polarity", "polarity (Uint8)", base.DEC))
pf.p_policy_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.policy", "policy (Uint8)", base.DEC))
pf.p_poly_temp_warn_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.poly_temp_warn", "poly_temp_warn (Uint8)", base.DEC))
pf.p_port_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.port", "port (Uint16)", base.DEC))
pf.p_pose_id_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.pose_id", "pose_id (Uint32)", base.DEC))
pf.p_position_quality_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.position_quality", "position_quality (Uint8)", base.DEC))
pf.p_power_setting_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.power_setting", "power_setting (Uint8)", base.DEC))
pf.p_presence_vector_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.presence_vector", "presence_vector (Uint16)", base.DEC))
pf.p_presence_vector_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.presence_vector", "presence_vector (Uint32)", base.DEC))
pf.p_presence_vector_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.presence_vector", "presence_vector (Uint8)", base.DEC))
pf.p_pressure_float32 = register_field(ProtoField.float("packbot_jaus.p.pressure", "pressure (Float32)", base.DEC))
pf.p_primary_status_code_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.primary_status_code", "primary_status_code (Uint8)", base.DEC))
pf.p_progress_int16 = register_field(ProtoField.int16("packbot_jaus.p.progress", "progress (Int16)", base.DEC))
pf.p_progress_int32 = register_field(ProtoField.int32("packbot_jaus.p.progress", "progress (Int32)", base.DEC))
pf.p_query_field_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.query_field", "query_field (Uint8)", base.DEC))
pf.p_query_message_size_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.query_message_size", "query_message_size (Uint32)", base.DEC))
pf.p_query_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.query_type", "query_type (Uint8)", base.DEC))
pf.p_radio_preset_int32 = register_field(ProtoField.int32("packbot_jaus.p.radio_preset", "radio_preset (Int32)", base.DEC))
pf.p_rate_float32 = register_field(ProtoField.float("packbot_jaus.p.rate", "rate (Float32)", base.DEC))
pf.p_rate_int32 = register_field(ProtoField.int32("packbot_jaus.p.rate", "rate (Int32)", base.DEC))
pf.p_rate_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.rate", "rate (Uint8)", base.DEC))
pf.p_rate_alarm_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.rate_alarm", "rate_alarm (Uint8)", base.DEC))
pf.p_rate_limit_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.rate_limit", "rate_limit (Uint8)", base.DEC))
pf.p_rawOdomDistance_m_float32 = register_field(ProtoField.float("packbot_jaus.p.rawOdomDistance_m", "rawOdomDistance_m (Float32)", base.DEC))
pf.p_rawOdomTheta_rad_float32 = register_field(ProtoField.float("packbot_jaus.p.rawOdomTheta_rad", "rawOdomTheta_rad (Float32)", base.DEC))
pf.p_rawOdomX_m_float32 = register_field(ProtoField.float("packbot_jaus.p.rawOdomX_m", "rawOdomX_m (Float32)", base.DEC))
pf.p_rawOdomY_m_float32 = register_field(ProtoField.float("packbot_jaus.p.rawOdomY_m", "rawOdomY_m (Float32)", base.DEC))
pf.p_reader_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.reader", "reader (Uint8)", base.DEC))
pf.p_receive_time_int64 = register_field(ProtoField.int64("packbot_jaus.p.receive_time", "receive_time (Int64)", base.DEC))
pf.p_remaining_float32 = register_field(ProtoField.float("packbot_jaus.p.remaining", "remaining (Float32)", base.DEC))
pf.p_remove_number_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.remove_number", "remove_number (Uint16)", base.DEC))
pf.p_replay_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.replay", "replay (Uint8)", base.DEC))
pf.p_replaying_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.replaying", "replaying (Uint8)", base.DEC))
pf.p_reply_time_int64 = register_field(ProtoField.int64("packbot_jaus.p.reply_time", "reply_time (Int64)", base.DEC))
pf.p_reply_time_gps_int64 = register_field(ProtoField.int64("packbot_jaus.p.reply_time_gps", "reply_time_gps (Int64)", base.DEC))
pf.p_request_granted_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.request_granted", "request_granted (Uint8)", base.DEC))
pf.p_request_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.request_id", "request_id (Uint8)", base.DEC))
pf.p_reset_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.reset", "reset (Uint8)", base.DEC))
pf.p_response_int32 = register_field(ProtoField.int32("packbot_jaus.p.response", "response (Int32)", base.DEC))
pf.p_response_code_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.response_code", "response_code (Uint8)", base.DEC))
pf.p_result_code_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.result_code", "result_code (Uint32)", base.DEC))
pf.p_result_num_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.result_num", "result_num (Uint8)", base.DEC))
pf.p_result_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.result_type", "result_type (Uint8)", base.DEC))
pf.p_rightEncOdom_m_float32 = register_field(ProtoField.float("packbot_jaus.p.rightEncOdom_m", "rightEncOdom_m (Float32)", base.DEC))
pf.p_rightMotorAmp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.rightMotorAmp_c", "rightMotorAmp_c (Float32)", base.DEC))
pf.p_rightMotorEnc_float32 = register_field(ProtoField.float("packbot_jaus.p.rightMotorEnc", "rightMotorEnc (Float32)", base.DEC))
pf.p_rightMotor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.rightMotor_a", "rightMotor_a (Float32)", base.DEC))
pf.p_rightMotor_c_float32 = register_field(ProtoField.float("packbot_jaus.p.rightMotor_c", "rightMotor_c (Float32)", base.DEC))
pf.p_rightPiltMotor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.rightPiltMotor_a", "rightPiltMotor_a (Float32)", base.DEC))
pf.p_rightPiltTemp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.rightPiltTemp_c", "rightPiltTemp_c (Float32)", base.DEC))
pf.p_rightSideboard_c_float32 = register_field(ProtoField.float("packbot_jaus.p.rightSideboard_c", "rightSideboard_c (Float32)", base.DEC))
pf.p_robot_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.robot_type", "robot_type (Uint8)", base.DEC))
pf.p_rotation_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation", "rotation (Float32)", base.DEC))
pf.p_rotation_m00_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m00", "rotation_m00 (Float32)", base.DEC))
pf.p_rotation_m01_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m01", "rotation_m01 (Float32)", base.DEC))
pf.p_rotation_m02_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m02", "rotation_m02 (Float32)", base.DEC))
pf.p_rotation_m10_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m10", "rotation_m10 (Float32)", base.DEC))
pf.p_rotation_m11_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m11", "rotation_m11 (Float32)", base.DEC))
pf.p_rotation_m12_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m12", "rotation_m12 (Float32)", base.DEC))
pf.p_rotation_m20_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m20", "rotation_m20 (Float32)", base.DEC))
pf.p_rotation_m21_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m21", "rotation_m21 (Float32)", base.DEC))
pf.p_rotation_m22_float32 = register_field(ProtoField.float("packbot_jaus.p.rotation_m22", "rotation_m22 (Float32)", base.DEC))
pf.p_runtimeHours_float32 = register_field(ProtoField.float("packbot_jaus.p.runtimeHours", "runtimeHours (Float32)", base.DEC))
pf.p_runtime_chassis_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.runtime_chassis", "runtime_chassis (Uint32)", base.DEC))
pf.p_runtime_etess_hours_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.runtime_etess_hours", "runtime_etess_hours (Uint32)", base.DEC))
pf.p_runtime_gpcs_hours_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.runtime_gpcs_hours", "runtime_gpcs_hours (Uint32)", base.DEC))
pf.p_runtime_grip_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.runtime_grip", "runtime_grip (Uint32)", base.DEC))
pf.p_runtime_head_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.runtime_head", "runtime_head (Uint32)", base.DEC))
pf.p_runtime_link_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.runtime_link", "runtime_link (Uint32)", base.DEC))
pf.p_runtime_neck_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.runtime_neck", "runtime_neck (Uint32)", base.DEC))
pf.p_runtime_turret_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.runtime_turret", "runtime_turret (Uint32)", base.DEC))
pf.p_secondary_status_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.secondary_status", "secondary_status (Uint8)", base.DEC))
pf.p_secondary_status_code_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.secondary_status_code", "secondary_status_code (Uint32)", base.DEC))
pf.p_secs_remaining_int32 = register_field(ProtoField.int32("packbot_jaus.p.secs_remaining", "secs_remaining (Int32)", base.DEC))
pf.p_send_time_int64 = register_field(ProtoField.int64("packbot_jaus.p.send_time", "send_time (Int64)", base.DEC))
pf.p_send_time_gps_int64 = register_field(ProtoField.int64("packbot_jaus.p.send_time_gps", "send_time_gps (Int64)", base.DEC))
pf.p_sensitivity_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.sensitivity", "sensitivity (Uint8)", base.DEC))
pf.p_sequence_number_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.sequence_number", "sequence_number (Uint8)", base.DEC))
pf.p_serial_number_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.serial_number", "serial_number (Uint32)", base.DEC))
pf.p_service_count_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.service_count", "service_count (Uint8)", base.DEC))
pf.p_shoulderMotor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.shoulderMotor_a", "shoulderMotor_a (Float32)", base.DEC))
pf.p_shoulderTemp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.shoulderTemp_c", "shoulderTemp_c (Float32)", base.DEC))
pf.p_shutter_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.shutter", "shutter (Uint16)", base.DEC))
pf.p_speaker_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.speaker", "speaker (Uint32)", base.DEC))
pf.p_speed_float32 = register_field(ProtoField.float("packbot_jaus.p.speed", "speed (Float32)", base.DEC))
pf.p_spool_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.spool_type", "spool_type (Uint8)", base.DEC))
pf.p_sr_update_num_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.sr_update_num", "sr_update_num (Uint32)", base.DEC))
pf.p_sr_x_float32 = register_field(ProtoField.float("packbot_jaus.p.sr_x", "sr_x (Float32)", base.DEC))
pf.p_sr_y_float32 = register_field(ProtoField.float("packbot_jaus.p.sr_y", "sr_y (Float32)", base.DEC))
pf.p_sr_z_float32 = register_field(ProtoField.float("packbot_jaus.p.sr_z", "sr_z (Float32)", base.DEC))
pf.p_state_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.state", "state (Uint8)", base.DEC))
pf.p_state_data_field_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.state_data_field_type", "state_data_field_type (Uint8)", base.DEC))
pf.p_status_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.status", "status (Uint8)", base.DEC))
pf.p_status1_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.status1", "status1 (Uint8)", base.DEC))
pf.p_status10_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.status10", "status10 (Uint8)", base.DEC))
pf.p_status3_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.status3", "status3 (Uint8)", base.DEC))
pf.p_status5_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.status5", "status5 (Uint8)", base.DEC))
pf.p_status_1_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.status_1", "status_1 (Uint8)", base.DEC))
pf.p_status_2_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.status_2", "status_2 (Uint8)", base.DEC))
pf.p_status_length_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.status_length", "status_length (Uint8)", base.DEC))
pf.p_step_float32 = register_field(ProtoField.float("packbot_jaus.p.step", "step (Float32)", base.DEC))
pf.p_stored_result_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.stored_result", "stored_result (Uint8)", base.DEC))
pf.p_stream1_int16 = register_field(ProtoField.int16("packbot_jaus.p.stream1", "stream1 (Int16)", base.DEC))
pf.p_stream1_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.stream1", "stream1 (Uint8)", base.DEC))
pf.p_stream2_int16 = register_field(ProtoField.int16("packbot_jaus.p.stream2", "stream2 (Int16)", base.DEC))
pf.p_stream2_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.stream2", "stream2 (Uint8)", base.DEC))
pf.p_stream_def_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.stream_def", "stream_def (Uint8)", base.DEC))
pf.p_stream_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.stream_id", "stream_id (Uint8)", base.DEC))
pf.p_sub_camera_selection_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.sub_camera_selection", "sub_camera_selection (Uint8)", base.DEC))
pf.p_subsystem_count_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.subsystem_count", "subsystem_count (Uint8)", base.DEC))
pf.p_subsystem_id_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.subsystem_id", "subsystem_id (Uint8)", base.DEC))
pf.p_sys_ctls_float32 = register_field(ProtoField.float("packbot_jaus.p.sys_ctls", "sys_ctls (Float32)", base.DEC))
pf.p_system_id_float32 = register_field(ProtoField.float("packbot_jaus.p.system_id", "system_id (Float32)", base.DEC))
pf.p_system_status_1_float32 = register_field(ProtoField.float("packbot_jaus.p.system_status_1", "system_status_1 (Float32)", base.DEC))
pf.p_system_status_2_float32 = register_field(ProtoField.float("packbot_jaus.p.system_status_2", "system_status_2 (Float32)", base.DEC))
pf.p_task_id_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.task_id", "task_id (Uint16)", base.DEC))
pf.p_tau320_spot_meter_float32 = register_field(ProtoField.float("packbot_jaus.p.tau320_spot_meter", "tau320_spot_meter (Float32)", base.DEC))
pf.p_tau_accessory_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.tau_accessory", "tau_accessory (Uint8)", base.DEC))
pf.p_temp_float32 = register_field(ProtoField.float("packbot_jaus.p.temp", "temp (Float32)", base.DEC))
pf.p_temperature_float32 = register_field(ProtoField.float("packbot_jaus.p.temperature", "temperature (Float32)", base.DEC))
pf.p_test_id_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.test_id", "test_id (Uint16)", base.DEC))
pf.p_tilt_float32 = register_field(ProtoField.float("packbot_jaus.p.tilt", "tilt (Float32)", base.DEC))
pf.p_time_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.time", "time (Uint32)", base.DEC))
pf.p_time_elapsed_int32 = register_field(ProtoField.int32("packbot_jaus.p.time_elapsed", "time_elapsed (Int32)", base.DEC))
pf.p_time_stamp_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.time_stamp", "time_stamp (Uint32)", base.DEC))
pf.p_timestamp_int64 = register_field(ProtoField.int64("packbot_jaus.p.timestamp", "timestamp (Int64)", base.DEC))
pf.p_total_steps_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.total_steps", "total_steps (Uint8)", base.DEC))
pf.p_track_v_float32 = register_field(ProtoField.float("packbot_jaus.p.track_v", "track_v (Float32)", base.DEC))
pf.p_transfer_case_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.transfer_case", "transfer_case (Uint8)", base.DEC))
pf.p_turretMotor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.turretMotor_a", "turretMotor_a (Float32)", base.DEC))
pf.p_turretTemp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.turretTemp_c", "turretTemp_c (Float32)", base.DEC))
pf.p_turret_v_float32 = register_field(ProtoField.float("packbot_jaus.p.turret_v", "turret_v (Float32)", base.DEC))
pf.p_type_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.type", "type (Uint16)", base.DEC))
pf.p_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.type", "type (Uint8)", base.DEC))
pf.p_uid_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.uid", "uid (Uint16)", base.DEC))
pf.p_unit_of_measure_1_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.unit_of_measure_1", "unit_of_measure_1 (Uint8)", base.DEC))
pf.p_unit_of_measure_2_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.unit_of_measure_2", "unit_of_measure_2 (Uint8)", base.DEC))
pf.p_units_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.units", "units (Uint8)", base.DEC))
pf.p_update_status_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.update_status", "update_status (Uint8)", base.DEC))
pf.p_upper_limit_data_field_type_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.upper_limit_data_field_type", "upper_limit_data_field_type (Uint8)", base.DEC))
pf.p_uptime_seconds_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.uptime_seconds", "uptime_seconds (Uint32)", base.DEC))
pf.p_utmEasting_m_int32 = register_field(ProtoField.int32("packbot_jaus.p.utmEasting_m", "utmEasting_m (Int32)", base.DEC))
pf.p_utmEasting_mm_int32 = register_field(ProtoField.int32("packbot_jaus.p.utmEasting_mm", "utmEasting_mm (Int32)", base.DEC))
pf.p_utmNorthing_m_int32 = register_field(ProtoField.int32("packbot_jaus.p.utmNorthing_m", "utmNorthing_m (Int32)", base.DEC))
pf.p_utmNorthing_mm_int32 = register_field(ProtoField.int32("packbot_jaus.p.utmNorthing_mm", "utmNorthing_mm (Int32)", base.DEC))
pf.p_utmZone_int32 = register_field(ProtoField.int32("packbot_jaus.p.utmZone", "utmZone (Int32)", base.DEC))
pf.p_value_float64 = register_field(ProtoField.double("packbot_jaus.p.value", "value (Float64)", base.DEC))
pf.p_value_present_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.value_present", "value_present (Uint8)", base.DEC))
pf.p_version_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.version", "version (Uint16)", base.DEC))
pf.p_vertical_resolution_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.vertical_resolution", "vertical_resolution (Uint16)", base.DEC))
pf.p_video_data_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.video_data", "video_data (Uint8)", base.DEC))
pf.p_visible_brightness_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.visible_brightness", "visible_brightness (Uint8)", base.DEC))
pf.p_warning_flags_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.warning_flags", "warning_flags (Uint16)", base.DEC))
pf.p_waypoint_count_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.waypoint_count", "waypoint_count (Uint16)", base.DEC))
pf.p_waypoint_number_uint16 = register_field(ProtoField.uint16("packbot_jaus.p.waypoint_number", "waypoint_number (Uint16)", base.DEC))
pf.p_wristMotor_a_float32 = register_field(ProtoField.float("packbot_jaus.p.wristMotor_a", "wristMotor_a (Float32)", base.DEC))
pf.p_wristTemp_c_float32 = register_field(ProtoField.float("packbot_jaus.p.wristTemp_c", "wristTemp_c (Float32)", base.DEC))
pf.p_x_position_float32 = register_field(ProtoField.float("packbot_jaus.p.x_position", "x_position (Float32)", base.DEC))
pf.p_y_position_float32 = register_field(ProtoField.float("packbot_jaus.p.y_position", "y_position (Float32)", base.DEC))
pf.p_zero_a2d_count_uint32 = register_field(ProtoField.uint32("packbot_jaus.p.zero_a2d_count", "zero_a2d_count (Uint32)", base.DEC))
pf.p_zero_quench_float32 = register_field(ProtoField.float("packbot_jaus.p.zero_quench", "zero_quench (Float32)", base.DEC))
pf.p_zoom_int32 = register_field(ProtoField.int32("packbot_jaus.p.zoom", "zoom (Int32)", base.DEC))
pf.p_zoom_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.zoom", "zoom (Uint8)", base.DEC))
pf.p_zoom_multiplier_uint8 = register_field(ProtoField.uint8("packbot_jaus.p.zoom_multiplier", "zoom_multiplier (Uint8)", base.DEC))


packbot_jaus.fields = f_array

function packbot_jaus.dissector(buffer, pinfo, tree)
    local total_length = buffer:len()
    if total_length < 16 then return end

    pinfo.cols.protocol = packbot_jaus.name
    
    local msg_offset = 0
    local msg_count = 0
    
    while msg_offset + 16 <= total_length do
        msg_count = msg_count + 1
        
        local cmd_code_val = buffer(msg_offset + 2, 2):le_uint()
        local cmd_name = command_codes[cmd_code_val] or "Unknown Command"
        
        if msg_count == 1 then
            pinfo.cols.info:set(string.format("JAUS 0x%04X: %s", cmd_code_val, cmd_name))
        else
            pinfo.cols.info:append(string.format(" | 0x%04X: %s", cmd_code_val, cmd_name))
        end

        local dc_val = buffer(msg_offset + 12, 2):le_uint()
        -- Handle both Lua 5.1/5.2 bitops
        local payload_size = 0
        if bit and bit.band then
            payload_size = bit.band(dc_val, 0x0FFF)
        elseif bit32 and bit32.band then
            payload_size = bit32.band(dc_val, 0x0FFF)
        else
            payload_size = dc_val % 4096 -- fallback
        end
        local msg_len = 16 + payload_size
        
        if msg_offset + msg_len > total_length then
            msg_len = total_length - msg_offset
        end
        
        local msg_tree = tree:add(packbot_jaus, buffer(msg_offset, msg_len), "PackBot JAUS Protocol (Message " .. msg_count .. ")")
        
        local props_tree = msg_tree:add_le(pf.properties, buffer(msg_offset + 0, 2))
        props_tree:add_le(pf.prop_version, buffer(msg_offset + 0, 2))
        props_tree:add_le(pf.prop_exp, buffer(msg_offset + 0, 2))
        props_tree:add_le(pf.prop_sc, buffer(msg_offset + 0, 2))
        props_tree:add_le(pf.prop_ack, buffer(msg_offset + 0, 2))
        props_tree:add_le(pf.prop_prio, buffer(msg_offset + 0, 2))

        msg_tree:add_le(pf.cmd_code, buffer(msg_offset + 2, 2))
        
        local dest_tree = msg_tree:add("Destination Address")
        dest_tree:add(pf.dest_inst, buffer(msg_offset + 4, 1))
        dest_tree:add(pf.dest_comp, buffer(msg_offset + 5, 1))
        dest_tree:add(pf.dest_node, buffer(msg_offset + 6, 1))
        dest_tree:add(pf.dest_sub, buffer(msg_offset + 7, 1))

        local src_tree = msg_tree:add("Source Address")
        src_tree:add(pf.src_inst, buffer(msg_offset + 8, 1))
        src_tree:add(pf.src_comp, buffer(msg_offset + 9, 1))
        src_tree:add(pf.src_node, buffer(msg_offset + 10, 1))
        src_tree:add(pf.src_sub, buffer(msg_offset + 11, 1))

        local dc_tree = msg_tree:add_le(pf.data_control, buffer(msg_offset + 12, 2))
        dc_tree:add_le(pf.dc_flag, buffer(msg_offset + 12, 2))
        dc_tree:add_le(pf.dc_size, buffer(msg_offset + 12, 2))

        msg_tree:add_le(pf.seq_no, buffer(msg_offset + 14, 2))
        
        local payload_len = msg_len - 16
        if payload_len > 0 then
            local p_tree = msg_tree:add("Payload Data")
            local offset = msg_offset + 16
            local length = msg_offset + msg_len
            
            if false then
            elseif cmd_code_val == 0x0001 then
                if offset + 1 <= length then p_tree:add_le(pf.p_authority_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0006 then
                if offset + 2 <= length then p_tree:add_le(pf.p_emergency_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0007 then
                if offset + 2 <= length then p_tree:add_le(pf.p_emergency_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0008 then
                if offset + 2 <= length then p_tree:add_le(pf.p_command_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 4 <= length then p_tree:add_le(pf.p_presence_vector_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0009 then
                if offset + 2 <= length then p_tree:add_le(pf.p_command_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_instance_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_response_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x000a then
                if offset + 2 <= length then p_tree:add_le(pf.p_command_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_instance_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x000b then
                if offset + 2 <= length then p_tree:add_le(pf.p_command_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_instance_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x000c then
                if offset + 2 <= length then p_tree:add_le(pf.p_command_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_instance_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x000d then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_authority_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x000e then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x000f then
                if offset + 1 <= length then p_tree:add_le(pf.p_response_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0011 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_time_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 2 <= length then p_tree:add_le(pf.p_date_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x01f0 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_message_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_boundary_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_limit_data_field_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_lower_limit_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_upper_limit_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_query_message_size_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) offset = length end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x01f1 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_message_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_boundary_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_limit_data_field_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_lower_limit_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_upper_limit_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_query_message_size_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) offset = length end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x01f2 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_message_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x01f3 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_message_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_response_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x01f4 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_response_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0200 then
                if offset + 1 <= length then p_tree:add_le(pf.p_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0201 then
                if offset + 1 <= length then p_tree:add_le(pf.p_data_link_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0202 then
                if offset + 1 <= length then p_tree:add_le(pf.p_data_link_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0405 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0406 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_main_propulsion_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_parking_brake_and_horn_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_gear_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_transfer_case_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0407 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0408 then
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x040a then
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x040c then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_waypoint_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x040d then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_waypoint_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x040f then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_path_segment_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0410 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_path_segment_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0601 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_joints_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0602 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_joints_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0603 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_joints_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0604 then
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0605 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0606 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_coordinate_system_definition_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0607 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_joints_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_number_of_poses_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0608 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_of_poses_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0801 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_mode_indicator_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0802 then
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0805 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_horizontal_resolution_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_vertical_resolution_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_frame_rate_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_shutter_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_imagery_control_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_audio_control_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0806 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_audio_format_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_image_format_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_format_option_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0a20 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_message_properties_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_local_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_number_of_objects_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0a21 then
                if offset + 1 <= length then p_tree:add_le(pf.p_metadata_options_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_feature_class_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_number_of_string_characters_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0a22 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_local_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_number_of_object_ids_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 4 <= length then p_tree:add_le(pf.p_object_id_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0d01 then
                if offset + 1 <= length then p_tree:add_le(pf.p_number_of_command_interfaces_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0e00 then
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_append_flag_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0e01 then
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0e02 then
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_task_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0e03 then
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_task_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0e04 then
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_task_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0e05 then
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_task_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_number_of_messages_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x0e06 then
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_task_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_remove_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2011 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x21f0 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_message_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2200 then
                if offset + 1 <= length then p_tree:add_le(pf.p_data_link_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2400 then
                if offset + 4 <= length then p_tree:add_le(pf.p_presence_vector_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2401 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2402 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2403 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2404 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2405 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2406 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2407 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x240c then
                if offset + 2 <= length then p_tree:add_le(pf.p_waypoint_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x240d then
                if offset + 2 <= length then p_tree:add_le(pf.p_waypoint_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x240f then
                if offset + 2 <= length then p_tree:add_le(pf.p_path_segment_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2410 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_path_segment_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2800 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2802 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2805 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2806 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2a21 then
                if offset + 2 <= length then p_tree:add_le(pf.p_feature_class_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2a22 then
                if offset + 1 <= length then p_tree:add_le(pf.p_local_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_feature_class_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2b00 then
                if offset + 1 <= length then p_tree:add_le(pf.p_query_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2b01 then
                if offset + 1 <= length then p_tree:add_le(pf.p_query_field_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2d01 then
                if offset + 1 <= length then p_tree:add_le(pf.p_number_information_interfaces_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x2e01 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_task_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_uid_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4001 then
                if offset + 1 <= length then p_tree:add_le(pf.p_authority_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4002 then
                if offset + 1 <= length then p_tree:add_le(pf.p_primary_status_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_secondary_status_code_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x400d then
                if offset + 1 <= length then p_tree:add_le(pf.p_subsystem_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_node_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_component_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_instance_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_authority_code_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4011 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_time_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 2 <= length then p_tree:add_le(pf.p_date_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x41f0 then
                if offset + 1 <= length then p_tree:add_le(pf.p_count_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_message_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_boundary_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_limit_data_field_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_lower_limit_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_upper_limit_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_data_field_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_event_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_query_message_size_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) offset = length end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x41f1 then
                if offset + 1 <= length then p_tree:add_le(pf.p_event_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_message_code_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_sequence_number_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_message_size_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) offset = length end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4200 then
                if offset + 1 <= length then p_tree:add_le(pf.p_data_link_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_data_link_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4201 then
                if offset + 1 <= length then p_tree:add_le(pf.p_data_link_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4400 then
                if offset + 4 <= length then p_tree:add_le(pf.p_presence_vector_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4401 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_odometer_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4402 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 4 <= length then p_tree:add_le(pf.p_time_stamp_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4403 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 4 <= length then p_tree:add_le(pf.p_time_stamp_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4404 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 4 <= length then p_tree:add_le(pf.p_time_stamp_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4405 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4406 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_main_propulsion_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_parking_brake_and_horn_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_gear_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_transfer_case_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4407 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4408 then
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x440a then
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x440b then
                if offset + 2 <= length then p_tree:add_le(pf.p_waypoint_count_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x440c then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_waypoint_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x440d then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_waypoint_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x440e then
                if offset + 2 <= length then p_tree:add_le(pf.p_path_segment_count_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x440f then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_path_segment_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4410 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_path_segment_number_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4601 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_joints_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4602 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_joints_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4603 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_joints_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4604 then
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4605 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_joints_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4800 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4801 then
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_count_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4802 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_time_stamp_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_confidence_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_object_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4804 then
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4805 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_max_horizontal_resolution_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_min_horizontal_resolution_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_max_vertical_resolution_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_min_vertical_resolution_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_min_frame_rate_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_max_frame_rate_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_min_shutter_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_max_shutter_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_imagery_control_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_audio_control_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4806 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_audio_format_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_audio_format2_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_image_format_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_image_format2_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_image_format3_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_image_format4_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_format_option_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4807 then
                if offset + 1 <= length then p_tree:add_le(pf.p_video_data_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4a20 then
                if offset + 1 <= length then p_tree:add_le(pf.p_local_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_number_of_object_ids_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4a21 then
                if offset + 2 <= length then p_tree:add_le(pf.p_feature_class_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_number_of_string_characters_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4a22 then
                if offset + 1 <= length then p_tree:add_le(pf.p_local_request_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_feature_class_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4a23 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4b00 then
                if offset + 1 <= length then p_tree:add_le(pf.p_query_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_authority_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_type_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4b01 then
                if offset + 1 <= length then p_tree:add_le(pf.p_node_count_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4b02 then
                if offset + 1 <= length then p_tree:add_le(pf.p_subsystem_count_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4b03 then
                if offset + 1 <= length then p_tree:add_le(pf.p_service_count_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4d00 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4d01 then
                if offset + 1 <= length then p_tree:add_le(pf.p_number_information_interfaces_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4e00 then
                if offset + 1 <= length then p_tree:add_le(pf.p_spool_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x4e01 then
                if offset + 1 <= length then p_tree:add_le(pf.p_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_status_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_secondary_status_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_mission_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_task_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_uid_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x6000 then
                if offset + 4 <= length then p_tree:add_le(pf.p_odomX_m_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_odomY_m_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_odomTheta_rad_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_odomDistance_m_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x6001 then
                if offset + 4 <= length then p_tree:add_le(pf.p_rawOdomX_m_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rawOdomY_m_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rawOdomTheta_rad_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rawOdomDistance_m_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x6002 then
                if offset + 4 <= length then p_tree:add_le(pf.p_leftMotorEnc_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rightMotorEnc_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_leftEncOdom_m_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rightEncOdom_m_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x6003 then
                if offset + 4 <= length then p_tree:add_le(pf.p_leftMotor_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rightMotor_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rightSideboard_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_flipperMotor_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_leftMotorAmp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rightMotorAmp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x6004 then
                if offset + 4 <= length then p_tree:add_le(pf.p_track_v_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_flipper_v_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x6005 then
                if offset + 4 <= length then p_tree:add_le(pf.p_flipper_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_leftMotor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rightMotor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x6006 then
                if offset + 4 <= length then p_tree:add_le(pf.p_runtimeHours_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0x6007 then
                if offset + 4 <= length then p_tree:add_le(pf.p_utmZone_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_utmNorthing_m_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_utmNorthing_mm_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_utmEasting_m_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_utmEasting_mm_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xa002 then
                if offset + 4 <= length then p_tree:add_le(pf.p_gripX_m_s_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gripY_m_s_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gripZ_m_s_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xa003 then
                if offset + 4 <= length then p_tree:add_le(pf.p_headX_m_s_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_headY_m_s_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_headZ_m_s_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xa004 then
                if offset + 4 <= length then p_tree:add_le(pf.p_turret_v_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_link1_v_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_link2_v_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xa005 then
                if offset + 4 <= length then p_tree:add_le(pf.p_turretMotor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_shoulderMotor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_elbow1Motor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_elbow2Motor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gripperMotor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_wristMotor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_leftPiltMotor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rightPiltMotor_a_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xa006 then
                if offset + 4 <= length then p_tree:add_le(pf.p_turretTemp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_shoulderTemp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_elbow1Temp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_elbow2Temp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gripperTemp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_wristTemp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_leftPiltTemp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rightPiltTemp_c_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xa007 then
                if offset + 1 <= length then p_tree:add_le(pf.p_numCollisions_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd002 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_power_setting_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd003 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 4 <= length then p_tree:add_le(pf.p_pose_id_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd007 then
                if offset + 1 <= length then p_tree:add_le(pf.p_device_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd009 then
                if offset + 1 <= length then p_tree:add_le(pf.p_tau_accessory_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_legacy_arch_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd00a then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 2 <= length then p_tree:add_le(pf.p_intensity_int16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd00d then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_enable_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd00e then
                if offset + 1 <= length then p_tree:add_le(pf.p_latch_command_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd00f then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 4 <= length then p_tree:add_le(pf.p_speaker_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_microphone_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd014 then
                if offset + 1 <= length then p_tree:add_le(pf.p_command_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd019 then
                if offset + 4 <= length then p_tree:add_le(pf.p_pc_ip_addr_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_accounts_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd020 then
                if offset + 4 <= length then p_tree:add_le(pf.p_radio_preset_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd026 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd027 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 4 <= length then p_tree:add_le(pf.p_speed_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd028 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_mode_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd029 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 4 <= length then p_tree:add_le(pf.p_fiber_feed_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd02a then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 4 <= length then p_tree:add_le(pf.p_fiber_length_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_full_spool_radius_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd02b then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_policy_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd02c then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_audible_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd02d then
                if offset + 1 <= length then p_tree:add_le(pf.p_payload_length_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd02e then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_enable_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd02f then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 4 <= length then p_tree:add_le(pf.p_x_position_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_y_position_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd030 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd031 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd039 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd040 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd042 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_command_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd043 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_mode_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd044 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_mute_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd045 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_sensitivity_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd047 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_audible_volume_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_visible_brightness_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd049 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd055 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_enable_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd056 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_replay_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd062 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_boxes_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd072 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_selections_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd075 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_control_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_control_value_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd201 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_zoom_multiplier_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_polarity_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_gain_level_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_brightness_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_perform_ffc_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_reset_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd202 then
                if offset + 2 <= length then p_tree:add_le(pf.p_presence_vector_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_sub_camera_selection_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_polarity_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_format_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_frame_rate_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_compression_rate_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd203 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 4 <= length then p_tree:add_le(pf.p_zoom_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_focus_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rate_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gain_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_icr_mode_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_focus_mode_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_exposure_mode_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd204 then
                if offset + 4 <= length then p_tree:add_le(pf.p_camera_bit_mask_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd20a then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_stream1_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_stream2_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd500 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_brightness_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_exposure_int16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd501 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_zoom_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_pan_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_tilt_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd503 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_stream_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_stream_def_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd510 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_enabled_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd511 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_command_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd512 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 2 <= length then p_tree:add_le(pf.p_command_int16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd513 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_closed_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd514 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_command_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xd800 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_mode_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_mcast_addr_size_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe001 then
                if offset + 1 <= length then p_tree:add_le(pf.p_device_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_test_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe00b then
                if offset + 1 <= length then p_tree:add_le(pf.p_motor_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe00c then
                if offset + 4 <= length then p_tree:add_le(pf.p_presence_vector_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe010 then
                if offset + 1 <= length then p_tree:add_le(pf.p_device_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe070 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe071 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe073 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe074 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_control_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe075 then
                if offset + 8 <= length then p_tree:add_le(pf.p_timestamp_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_control_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xe900 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 8 <= length then p_tree:add_le(pf.p_send_time_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 8 <= length then p_tree:add_le(pf.p_send_time_gps_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf001 then
                if offset + 4 <= length then p_tree:add_le(pf.p_date_time_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_device_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_test_id_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 4 <= length then p_tree:add_le(pf.p_result_code_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_stored_result_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_value_present_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 8 <= length then p_tree:add_le(pf.p_value_float64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf002 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_components_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf003 then
                if offset + 4 <= length then p_tree:add_le(pf.p_pose_id_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf004 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_batteries_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf005 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_batteries_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf006 then
                if offset + 1 <= length then p_tree:add_le(pf.p_request_granted_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf007 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_devices_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf009 then
                if offset + 4 <= length then p_tree:add_le(pf.p_payload_id_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf00a then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_illuminators_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf00b then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_motor_reports_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf00c then
                if offset + 4 <= length then p_tree:add_le(pf.p_presence_vector_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_leak_sensor_right_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_leak_sensor_left_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_runtime_chassis_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_runtime_neck_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_runtime_head_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_runtime_link_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_runtime_grip_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_runtime_etess_hours_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_runtime_gpcs_hours_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_runtime_turret_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_tau320_spot_meter_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_uptime_seconds_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf00d then
                if offset + 1 <= length then p_tree:add_le(pf.p_enabled_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf00e then
                if offset + 1 <= length then p_tree:add_le(pf.p_latch_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf00f then
                if offset + 4 <= length then p_tree:add_le(pf.p_speaker_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_microphone_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf010 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_version_reports_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf013 then
                if offset + 4 <= length then p_tree:add_le(pf.p_head_azimuth_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 8 <= length then p_tree:add_le(pf.p_body_latitude_float64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 8 <= length then p_tree:add_le(pf.p_body_longitude_float64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 4 <= length then p_tree:add_le(pf.p_body_altitude_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_body_azimuth_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_body_pitch_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_body_roll_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_position_quality_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_gps_time_valid_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gps_timestamp_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gps_hdop_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_gps_num_sv_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf014 then
                if offset + 1 <= length then p_tree:add_le(pf.p_update_status_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_current_step_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_total_steps_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_progress_int16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf020 then
                if offset + 4 <= length then p_tree:add_le(pf.p_radio_preset_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf023 then
                if offset + 1 <= length then p_tree:add_le(pf.p_robot_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_availability_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf024 then
                if offset + 4 <= length then p_tree:add_le(pf.p_distance_x_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_distance_y_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_distance_z_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m00_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m01_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m02_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m10_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m11_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m12_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m20_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m21_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_m22_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf027 then
                if offset + 4 <= length then p_tree:add_le(pf.p_speed_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_rotation_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf028 then
                if offset + 1 <= length then p_tree:add_le(pf.p_mode_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf029 then
                if offset + 4 <= length then p_tree:add_le(pf.p_remaining_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf02b then
                if offset + 1 <= length then p_tree:add_le(pf.p_policy_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf02c then
                if offset + 1 <= length then p_tree:add_le(pf.p_audible_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf02d then
                if offset + 1 <= length then p_tree:add_le(pf.p_payload_length_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf02e then
                if offset + 1 <= length then p_tree:add_le(pf.p_enabled_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf030 then
                if offset + 1 <= length then p_tree:add_le(pf.p_enabled_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf031 then
                if offset + 1 <= length then p_tree:add_le(pf.p_enabled_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_inversion_state_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf033 then
                if offset + 4 <= length then p_tree:add_le(pf.p_temperature_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_humidity_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf034 then
                if offset + 4 <= length then p_tree:add_le(pf.p_sr_x_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_sr_y_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_sr_z_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_sr_update_num_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_global_x_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_global_x_std_dev_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_global_y_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_global_y_std_dev_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_global_theta_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_local_x_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_local_y_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_local_theta_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_heading_dev_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_good_init_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf035 then
                if offset + 1 <= length then p_tree:add_le(pf.p_health_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf038 then
                if offset + 4 <= length then p_tree:add_le(pf.p_rate_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_rate_alarm_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_rate_limit_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_dose_alarm_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_dose_limit_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_temperature_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_units_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf040 then
                if offset + 1 <= length then p_tree:add_le(pf.p_monitor_status_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_sensors_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf041 then
                if offset + 4 <= length then p_tree:add_le(pf.p_sys_ctls_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_system_id_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_g_bar_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_h_bar_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_g_agent_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_h_agent_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_system_status_1_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_system_status_2_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 2 <= length then p_tree:add_le(pf.p_operating_mode_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_warning_flags_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_major_fault_flags_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_fault_flags_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 4 <= length then p_tree:add_le(pf.p_g_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_h_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_g_dose_type_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_h_dose_type_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_pressure_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_temp_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_batt_volt_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_alarm_mute_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_sensitivity_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_version_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_1_bar_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_2_bar_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_3_bar_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_1_peak_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_2_peak_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_3_peak_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_1_id_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_2_id_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_3_id_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_1_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_2_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_3_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_1_conc_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_2_conc_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_agent_3_conc_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf042 then
                if offset + 1 <= length then p_tree:add_le(pf.p_result_type_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_result_num_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_mixture_total_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_items_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf043 then
                if offset + 1 <= length then p_tree:add_le(pf.p_status_length_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf044 then
                if offset + 4 <= length then p_tree:add_le(pf.p_response_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_battery_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_time_elapsed_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_secs_remaining_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_mol_strength_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_florescence_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_complete_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_cancel_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_abort_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_error_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_progress_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf045 then
                if offset + 4 <= length then p_tree:add_le(pf.p_zero_a2d_count_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_one_a2d_count_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_cap_range_warn_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_clip_a2d_fail_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_file_fail_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_led_fail_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_battery_low_warn_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_poly_temp_warn_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_inlet_temp_warn_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf046 then
                if offset + 4 <= length then p_tree:add_le(pf.p_zero_quench_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_one_quench_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf047 then
                if offset + 1 <= length then p_tree:add_le(pf.p_audible_volume_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_visible_brightness_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf048 then
                if offset + 4 <= length then p_tree:add_le(pf.p_instrument_errors_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_instrument_notices_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_low_battery_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_sensors_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf049 then
                if offset + 4 <= length then p_tree:add_le(pf.p_instrument_status_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_neutron_counts_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_dose_rate_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_accumulated_dose_int32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_configuration_flags_2_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf04a then
                if offset + 4 <= length then p_tree:add_le(pf.p_serial_number_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_status1_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gamma_accum_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_battery_level_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_status5_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gamma_dose_rate_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_status3_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_reader_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_limit0_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_limit1_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_status10_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_counts_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_beta_accum_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_beta_dose_rate_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf04b then
                if offset + 4 <= length then p_tree:add_le(pf.p_serial_number_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_status_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_extended_status_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_accum_dose_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_dose_rate_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf04c then
                if offset + 4 <= length then p_tree:add_le(pf.p_serial_number_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_status_1_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_extended_status_1_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gamma_dose_1_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gamma_dose_rate_1_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_unit_of_measure_1_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gamma_dose_2_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_gamma_dose_rate_2_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_unit_of_measure_2_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_status_2_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf04d then
                if offset + 1 <= length then p_tree:add_le(pf.p_status_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf055 then
                if offset + 1 <= length then p_tree:add_le(pf.p_enabled_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf056 then
                if offset + 1 <= length then p_tree:add_le(pf.p_replaying_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf060 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_payloads_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf062 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_boxes_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf070 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_cameras_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf071 then
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_streams_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf072 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_selections_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf073 then
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_controls_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf074 then
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_control_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_min_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_max_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_step_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_values_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf075 then
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_control_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_control_value_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf201 then
                if offset + 1 <= length then p_tree:add_le(pf.p_zoom_multiplier_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_polarity_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_gain_level_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_brightness_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf202 then
                if offset + 1 <= length then p_tree:add_le(pf.p_sub_camera_selection_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_polarity_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_format_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_frame_rate_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_compression_rate_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf203 then
                if offset + 1 <= length then p_tree:add_le(pf.p_zoom_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_focus_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_rate_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_gain_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_icr_mode_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_focus_mode_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_exposure_mode_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf204 then
                if offset + 4 <= length then p_tree:add_le(pf.p_camera_bit_mask_uint32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf20a then
                if offset + 2 <= length then p_tree:add_le(pf.p_stream1_int16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 2 <= length then p_tree:add_le(pf.p_stream2_int16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf500 then
                if offset + 1 <= length then p_tree:add_le(pf.p_brightness_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 2 <= length then p_tree:add_le(pf.p_exposure_int16, buffer(offset, 2)) offset = offset + 2 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf501 then
                if offset + 1 <= length then p_tree:add_le(pf.p_zoom_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 4 <= length then p_tree:add_le(pf.p_pan_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset + 4 <= length then p_tree:add_le(pf.p_tilt_float32, buffer(offset, 4)) offset = offset + 4 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf502 then
                if offset + 1 <= length then p_tree:add_le(pf.p_num_payloads_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf503 then
                if offset + 1 <= length then p_tree:add_le(pf.p_stream_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_camera_id_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_stream_def_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf510 then
                if offset + 1 <= length then p_tree:add_le(pf.p_enabled_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf800 then
                if offset + 1 <= length then p_tree:add_le(pf.p_mode_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_mcast_addr_size_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf900 then
                if offset + 2 <= length then p_tree:add_le(pf.p_port_uint16, buffer(offset, 2)) offset = offset + 2 end
                if offset + 1 <= length then p_tree:add_le(pf.p_address_size_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xf901 then
                if offset + 1 <= length then p_tree:add_le(pf.p_presence_vector_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 8 <= length then p_tree:add_le(pf.p_send_time_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 8 <= length then p_tree:add_le(pf.p_receive_time_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 8 <= length then p_tree:add_le(pf.p_reply_time_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 8 <= length then p_tree:add_le(pf.p_send_time_gps_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset + 8 <= length then p_tree:add_le(pf.p_reply_time_gps_int64, buffer(offset, 8)) offset = offset + 8 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            elseif cmd_code_val == 0xffff then
                if offset + 1 <= length then p_tree:add_le(pf.p_payload0_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_payload1_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_payload2_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_payload3_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_payload4_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_payload5_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_payload6_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_payload7_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset + 1 <= length then p_tree:add_le(pf.p_num_accessory_ports_uint8, buffer(offset, 1)) offset = offset + 1 end
                if offset < length then p_tree:add(pf.payload_raw, buffer(offset, length - offset)) end
            else
                p_tree:add(pf.payload_raw, buffer(offset, length - offset))
            end

        end
        
        msg_offset = msg_offset + msg_len
    end
end

local udp_port = DissectorTable.get("udp.port")
udp_port:add(3794, packbot_jaus)
