module KeyboardLayout
  ( translateKeys,
    translateLeader,
    translateLeaders,
    translateMappings,
  )
where

import Data.Char (isAscii, toLower)
import Data.List (isPrefixOf, stripPrefix)
import Data.Maybe (fromMaybe)

translateLeader :: String -> Maybe String
translateLeader lhs = do
  suffix <- stripPrefix "<Space>" lhs `orElse` stripPrefix " " lhs
  let translated = translateKeys suffix
  if translated == suffix then Nothing else Just (' ' : translated)

translateLeaders :: [String] -> [String]
translateLeaders = fmap (fromMaybe "" . translateLeader)

translateMappings :: [String] -> [String]
translateMappings = fmap translate
  where
    translate lhs
      | not (all isAscii lhs) || "<Plug>" `isPrefixOf` lhs || "<SNR>" `isPrefixOf` lhs = ""
      | Just leader <- translateLeader lhs = leader
      -- A bare / or ? must not override the English . or , commands.
      | any (not . isAscii) alias = alias
      | otherwise = ""
      where
        alias = translateKeys lhs

translateKeys :: String -> String
translateKeys [] = []
translateKeys ('<' : rest) = case break (== '>') rest of
  (key, '>' : suffix) -> '<' : translateSpecial key ++ '>' : translateKeys suffix
  _ -> '<' : translateKeys rest
translateKeys (character : rest) = translateCharacter character : translateKeys rest

-- Neovim reports Ctrl letters in uppercase even without Shift.
translateSpecial :: String -> String
translateSpecial ['C', '-', key] = ['C', '-', translateCharacter (toLower key)]
translateSpecial [modifier, '-', key]
  | modifier `elem` "MAD" = [modifier, '-', translateCharacter key]
translateSpecial key = key

translateCharacter :: Char -> Char
translateCharacter character = case lookup character layout of
  Just translated -> translated
  Nothing -> character

layout :: [(Char, Char)]
layout =
  zip "qwertyuiopasdfghjklzxcvbnm" "йцукенгшщзфывапролдячсмить"
    ++ zip "QWERTYUIOPASDFGHJKLZXCVBNM" "ЙЦУКЕНГШЩЗФЫВАПРОЛДЯЧСМИТЬ"
    ++ zip "`[];',./" "ёхъжэбю."
    ++ zip "~{}:\"<>?" "ЁХЪЖЭБЮ,"

orElse :: Maybe a -> Maybe a -> Maybe a
orElse first second = case first of
  Just value -> Just value
  Nothing -> second
