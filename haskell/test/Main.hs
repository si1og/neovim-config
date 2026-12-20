module Main (main) where

import Control.Monad (unless)
import FileSearch (binaryFilePatterns)
import InputSource (inputSourceLabel)
import Session (SessionRef (..), decodeSession)
import System.Exit (exitFailure)

main :: IO ()
main = do
  let checks =
        [ ("%.[pP][nN][gG]$" `elem` binaryFilePatterns, "PNG search exclusion"),
          ("%.[pP][dD][fF]$" `elem` binaryFilePatterns, "PDF search exclusion"),
          (decodeSession "%Users%ilyasemenov%project.vim" == SessionRef "/Users/ilyasemenov/project" Nothing, "session directory"),
          (decodeSession "%Users%ilyasemenov%project%%feature.vim" == SessionRef "/Users/ilyasemenov/project" (Just "feature"), "session branch"),
          (inputSourceLabel "com.apple.keylayout.RussianWin" == "RU", "Russian input source"),
          (inputSourceLabel "com.apple.keylayout.US" == "EN", "English input source")
        ]
  mapM_ report checks
  unless (all fst checks) exitFailure
  where
    report (passed, name) = putStrLn $ (if passed then "PASS " else "FAIL ") ++ name
