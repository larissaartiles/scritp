#!/usr/bin/env bash
#
###############################################################################################
### Nome do script: align_star.slurm
### Carol Padilha - 08/07/2024 - last edited 18/07/2024
### This script is used at align step of circexplorer2 (first step) for circRNA assembly
### USAGE: sbatch align_star.slurm reference_genome_STAR_index read_1.fastq read_2.fastq outname
### Out file: 
###############################################################################################

#SBATCH --job-name=star-align
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=10
#SBATCH -o star-%j.out

###--------------------------------------------------------------------------------------###
### using variables to handle your jobs ###
###--------------------------------------------------------------------------------------###

### Name of the compute node
HOST=$(hostname)
echo $HOST; date; echo

### Defining variables
GENOME_DIR=$1
READ1=$2
READ2=$3
OUTNAME=$4

### number of threads for parallel tasks
Nthreads=$SLURM_CPUS_PER_TASK


### Create a temporary directory for this job

TMPDIR=/scr/${USER}-${SLURM_JOB_ID}
mkdir -p ${TMPDIR}
HOSTNAME=$(hostname)

###--------------------------------------------------------------------------------------###
### Loading useful modules ###
###--------------------------------------------------------------------------------------###

module load star
which star

################################################################################################
### checking files and creating working directories
################################################################################################
### firula
separator="###------------------------------------------------------------------###" 
printsep () { echo; echo $separator ; date ; echo $separator; echo ;}

### functions (Nicole)
checkNonEmpty()  { if ! [[ -s $1 ]] ; then echo "- File $1 zero sized!"; printsep; exit; fi; }
checkfile()      { if   [[ -f $1 ]] ; then size=$(ls -hs $1 | cut -d" " -f1); echo "$1 ($size) OK!"; checkNonEmpty $1 ; else echo "- File $1 not found!"; printsep; exit; fi; }
checkreadfile()  { if   [[ -r $1 ]] ; then echo "$1 readable OK!";  else echo "- File $1 not found!"; printsep; exit; fi; }
checkfilequiet() { if ! [[ -s $1 ]] ; then echo "- File $1 not found or zero sized!"; printsep; exit; fi; }
donotoverwrite() { if   [[ -s $1 ]] ; then echo "- File $1 exists! Do not overwrite!"; printsep; exit; fi; }
checkdir()       { if   [[ -d $1 ]] ; then echo "$1 OK!";  else echo "- Directory $1 not found!"; printsep; exit;  fi; }
chkmkdir()       { if   [[ -e $1 ]] ; then echo "$1 already exists. OK!";  else  mkdir -p $1 ; checkdir $1 ; fi; }
################################################################################################

checkfile ${GENOME_DIR}/SA

###--------------------------------------------------------------------------------------###
### Execute all analysis- runing star alignment
###--------------------------------------------------------------------------------------###

command="STAR --chimSegmentMin 10 --runThreadN ${Nthreads} --genomeDir ${GENOME_DIR} --readFilesIn ${READ1} ${READ2} --readFilesCommand zcat --outFileNamePrefix ${OUTNAME}"
#command="STAR --chimSegmentMin 10 --runThreadN ${Nthreads} --genomeDir ${GENOME_DIR} --readFilesIn ${READ1} ${READ2} --readFilesCommand zcat --outSAMtype BAM SortedByCoordinate --outFileNamePrefix ${OUTNAME}"
echo "### executing: $command"
time $command
echo "### done: $command"
echo; date; echo


###--------------------------------------------------------------------------------------###
### unload modules
###--------------------------------------------------------------------------------------###

module unload star

###--------------------------------------------------------------------------------------###
### clear the scratch for your colleagues
###--------------------------------------------------------------------------------------###

echo "## remove temporary directory"
if   [[ -d $TMPDIR ]] ; then
    echo "$TMPDIR found. Removing.";
    /bin/rm -rf $TMPDIR ;
else
    echo "- Directory $TMPDIR not found!";
fi

### Print the date and exit
date; echo

exit
