{ ... }:

{
  xdg.mimeApps.enable = true;

  # native Wayland for the Electron client
  home.sessionVariables.NIXOS_OZONE_WL = "1";

  programs.nixcord = {
    enable = true;

    discord = {
      # normal desktop app + Equicord
      electron = {
        enable = true;
        clientMod = "equicord";
        # mango isn't auto-detected, so name the secret store explicitly
        commandLineArgs = [ "--password-store=gnome-libsecret" ];
      };

      # Rust client (delete this line if not wanted)
      phoenix.enable = true;
    };

    config = {
      transparent = true;
      frameless = true;
      plugins = {
        accountPanelServerProfile.enable = true;
        alwaysAnimate.enable = false;
        alwaysExpandRoles.enable = true;
        anonymiseFileNames.enable = true;
        betterFolders.enable = true;
        betterRoleContext.enable = true;
        betterRoleDot.enable = true;
        betterSettings = {
          enable = true;
          disableFade = false;
        };
        betterUploadButton.enable = true;
        biggerStreamPreview.enable = true;
        blurNsfw.enable = true;
        callTimer = {
          enable = true;
          format = "human";
        };
        clearUrls.enable = true;
        consoleJanitor.enable = true;
        consoleShortcuts.enable = true;
        copyEmojiMarkdown.enable = true;
        crashHandler.enable = true;
        dearrow.enable = true;
        decor.enable = true;
        disableDeepLinks.enable = true;
        dontRoundMyTimestamps.enable = true;
        experiments.enable = true;
        expressionManager.enable = true;
        f8Break.enable = true;
        fakeNitro.enable = true;
        fakeProfileThemes.enable = true;
        fixCodeblockGap.enable = true;
        fixSpotifyEmbeds.enable = true;
        forceOwnerCrown.enable = true;
        friendInvites.enable = true;
        gameActivityToggle.enable = true;
        hideMedia.enable = true;
        iLoveSpam.enable = true;
        imageLink.enable = true;
        imageZoom = {
          enable = true;
          nearestNeighbour = true;
          size = 263.14102564102564;
          square = true;
          zoom = 2.0153885129182645;
          zoomSpeed = 1.6711094875273982;
        };
        memberCount.enable = true;
        messageLatency.enable = true;
        messageLinkEmbeds.enable = true;
        messageLogger.enable = true;
        mutualGroupDms.enable = true;
        noBlockedMessages.enable = true;
        noDevtoolsWarning.enable = true;
        noF1.enable = true;
        noOnboardingDelay.enable = true;
        noPendingCount.enable = true;
        noReplyMention.enable = true;
        noTrack.enable = true;
        noTypingAnimation.enable = true;
        onePingPerDm.enable = true;
        openInApp.enable = true;
        permissionsViewer.enable = true;
        pinDms = {
          enable = true;
          userBasedCategoryList = {
            "853621876551188490" = [ ];
          };
        };
        platformIndicators.enable = true;
        previewMessage.enable = true;
        quickReply.enable = true;
        reactErrorDecoder.enable = true;
        readAllNotificationsButton.enable = true;
        revealAllSpoilers.enable = true;
        reviewDb = {
          enable = true;
          reviewsDropdownState = true;
        };
        roleColorEverywhere.enable = true;
        sendTimestamps.enable = true;
        serverInfo.enable = true;
        settings = {
          enable = true;
          settingsLocation = "aboveActivity";
        };
        showConnections = {
          enable = true;
          iconSpacing = 0;
        };
        showHiddenChannels.enable = true;
        showHiddenThings.enable = true;
        showMeYourName.enable = true;
        silentTyping.enable = true;
        spotifyCrack.enable = true;
        spotifyShareCommands.enable = true;
        startupTimings.enable = true;
        streamerModeOnStream.enable = true;
        superReactionTweaks.enable = true;
        supportHelper.enable = true;
        translate = {
          enable = true;
          receivedOutput = "pl";
          sentInput = "pl";
        };
        typingIndicator.enable = true;
        typingTweaks.enable = true;
        userMessagesPronouns.enable = true;
        usrbg.enable = true;
        validReply.enable = true;
        validUser.enable = true;
        vcNarrator = {
          voice = null;
        };
        viewIcons = {
          enable = true;
          format = "png";
        };
        viewRaw.enable = true;
        voiceDownload.enable = true;
        webKeybinds.enable = true;
        whoReacted.enable = true;
      };
    };
  };
}
