module Main (main) where

import Control.Monad (unless)
import FileSearch (binaryFilePatterns)
import InputSource (inputSourceLabel)
import KeyboardLayout (translateKeys, translateLeader, translateLeaders, translateMappings)
import Session (SessionRef (..), decodeSession)
import System.Exit (exitFailure)

main :: IO ()
main = do
  let checks =
        [ (translateLeader "<Space>ee" == Just " уу", "lowercase leader translation"),
          (translateLeader " qQ" == Just " йЙ", "uppercase leader translation"),
          (translateLeaders ["<Space>ee", "gd", " qQ"] == [" уу", "", " йЙ"], "batched leader translation"),
          (translateKeys "rjk" == "кол", "Telescope key translation"),
          (translateKeys "/';" == ".эж", "Russian punctuation translation"),
          (translateMappings ["<M-j>", "<M-k>", "<A-J>"] == ["<M-о>", "<M-л>", "<A-О>"], "Option shortcuts"),
          (translateMappings ["<C-H>", "<C-W>d"] == ["<C-р>", "<C-ц>в"], "Ctrl shortcuts"),
          (translateMappings ["gd", "]h", "<S-Space>["] == ["пв", "ър", "<S-Space>х"], "multi-key shortcuts"),
          (translateMappings [" /", "/", "?", "<CR>", "<Plug>(test)", "пв"] == [" .", "", "", "", "", ""], "preserve commands and internal mappings"),
          ("%.[pP][nN][gG]$" `elem` binaryFilePatterns, "PNG search exclusion"),
          ("%.[pP][dD][fF]$" `elem` binaryFilePatterns, "PDF search exclusion"),
          (translateLeader "<Space>e<CR>" == Just " у<CR>", "special key is preserved"),
          (translateLeader "gd" == Nothing, "non-leader mapping is ignored"),
          (decodeSession "%Users%ilyasemenov%project.vim" == SessionRef "/Users/ilyasemenov/project" Nothing, "session directory"),
          (decodeSession "%Users%ilyasemenov%project%%feature.vim" == SessionRef "/Users/ilyasemenov/project" (Just "feature"), "session branch"),
          (inputSourceLabel "com.apple.keylayout.RussianWin" == "RU", "Russian input source"),
          (inputSourceLabel "com.apple.keylayout.US" == "EN", "English input source")
        ]
  mapM_ report checks
  unless (all fst checks) exitFailure
  where
    report (passed, name) = putStrLn $ (if passed then "PASS " else "FAIL ") ++ name
