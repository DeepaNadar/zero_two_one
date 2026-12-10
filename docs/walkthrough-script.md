# Walkthrough recording script

**Target runtime** 4 minutes 40 seconds. Start on a fresh demo install. Keep the app visible in portrait and use a temporary demo MPIN. Values and tick timing vary per run. A recorded walkthrough has yet to be published.

| Time | On screen | Suggested narration |
| --- | --- | --- |
| 0:00–0:30 | Sign in as `trader` with `Trader@123`. Set and confirm a temporary MPIN. | “Zero2One is a local Indian equity trading simulator. The funds and fills you see are simulated.” |
| 0:30–1:10 | Create a second watchlist in **Manage watchlists**, rename one list, drag it above the other, and press **Done**. On the first list, use **Add scrips** to add RELIANCE, TCS, and INFY. Open **Edit**, remove INFY, move TCS above RELIANCE, and save. | “I can organize multiple watchlists and reorder their scrips independently. The picker remembers which stocks are already in the active list.” |
| 1:10–1:35 | Open Market and point out live quotes and the tick flash. Open Profile, select **Stress**, show the configured 50 ticks/sec, and return to Market. | “All ten stocks share one market simulation. Stress targets five ticks per second per stock, and moving between screens keeps the current prices.” |
| 1:35–2:20 | Open RELIANCE, choose Buy, and enter `1000000` to show insufficient funds. Change to `2` and place the order. Show confirmation. From Market, buy `1` TCS share so Holdings has two positions. | “The estimate follows the live quote. The app captures one price at submission and stores the actual fill with the updated wallet and holding.” |
| 2:20–3:00 | Open Holdings. Point out invested value, current value, and aggregate P&L. Open **Sort**, switch to Symbol, then back to P&L. Leave the display visible briefly for live changes. | “Both positions use the shared live quotes. The P&L sort reacts when positions cross. The symbol sort keeps alphabetic order.” |
| 3:00–3:35 | Open the RELIANCE holding. Select Sell, enter `3` to show the holdings limit, then enter `1` and place the sell. Open Holdings to show one share remains. | “I cannot sell more shares than I hold. The sale credits the wallet and leaves the correct remaining cost basis.” |
| 3:35–4:00 | Open Orders, switch between All, Buy, and Sell, and open the latest execution. | “The order book groups saved executions by date. An order's recorded execution price remains fixed as the market moves.” |
| 4:00–4:40 | Briefly show the reordered watchlist, remaining holdings, and latest fill. Force-stop the process without clearing app data. Reopen, show the MPIN prompt, and unlock. Revisit Watchlist, Holdings, and the same order. | “A new process asks for MPIN. The watchlist and scrip ordering, wallet, holdings, and completed orders survive the restart. The live simulator starts again from its bundled prices.” |

Record the sorting segment with two open holdings. Market ticks are randomized, so the leaderboard may need more time to cross. If that happens, record a longer take and cut to the observed reorder. Keep the actual before-and-after order in the recording.

Before publishing, check the clip for notifications, device identifiers, and account information. Use the public demo credentials and a disposable MPIN. Once the video is hosted, add its real link to the README.
