{-# LANGUAGE TemplateHaskell #-}

module PluginRegistry (pluginRegistry) where

import Data.Maybe (fromMaybe)
import FileSearch (binaryFilePatterns)
import InputSource (inputSourceLabel)
import Neovim
import Session (SessionRef (..), decodeSession)

decodeSessionRpc :: String -> Neovim () [String]
decodeSessionRpc path =
  let session = decodeSession path
   in pure [sessionDirectory session, fromMaybe "" (sessionBranch session)]

inputSourceLabelRpc :: String -> Neovim () String
inputSourceLabelRpc = pure . inputSourceLabel

binaryFilePatternsRpc :: Neovim () [String]
binaryFilePatternsRpc = pure binaryFilePatterns

$(pure [])

configHelpers :: Neovim () NeovimPlugin
configHelpers =
  wrapPlugin
    Plugin
      { environment = (),
        exports =
          [ $(function "NvimConfigDecodeSession" 'decodeSessionRpc) Sync,
            $(function "NvimConfigInputSourceLabel" 'inputSourceLabelRpc) Sync,
            $(function "NvimConfigBinaryFilePatterns" 'binaryFilePatternsRpc) Sync
          ]
      }

pluginRegistry :: [Neovim () NeovimPlugin]
pluginRegistry = [configHelpers]
