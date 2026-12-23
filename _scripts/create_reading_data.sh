#!/bin/bash
#set -x
set -e

# ./create_reading_data.sh > reading.yml && vimdiff reading.yml ../_data/reading.yml
# Then copy and paste to real file
# The only differences are:
#  - year arrays
#  - imgsrc
#  - sometimes number of pages, if the book is on two lines in the spreadsheet
#  - finished books not included

# See these two help pages for information on the soffice --convert-to command
# https://help.libreoffice.org/25.2/en-US/text/shared/guide/convertfilters.html
# https://help.libreoffice.org/25.2/en-US/text/shared/guide/csv_params.html
booksods="/home/neil/Nextcloud/Documents/Books/Books.ods"
outdir="/home/neil/Projects/neilguertin-com/_scripts"
newbooksods="$outdir/Books.ods"
newbookscsv="$outdir/Books.csv"
cp "$booksods" "$newbooksods"

soffice --convert-to "csv:Text - txt - csv (StarCalc):124,34,76,,,,,,true,,,0" --outdir "$outdir" "$newbooksods"

idxof () {
    # From https://www.baeldung.com/linux/csv-parsing
    index=$(head -1 "$newbookscsv" | tr '|' '\n' | nl | grep -w "$1" | grep "$1"$ | tr -d " " | awk -F " " '{print $1}')
    echo $index
}

columns="$(idxof 'Title'),$(idxof 'Author'),$(idxof 'Status'),$(idxof 'Rating'),$(idxof 'Read Pages 2')"
cut -d "|" -f$columns $newbookscsv | tail -n +2 | tac > cut.csv

while IFS="|" read -r title author status pages rating
do
    if [ "$status" != "Finished" ]; then continue; fi
    if [[ "$title" == *":"* ]]; then title="\"$title\""; fi
    echo "    - title: $(echo $title | sed "y/’/'/")"
    echo "      author: $(echo $author | sed "y/’/'/")"
    echo "      pages: $pages"
    echo "      rating: $rating"
done < cut.csv
