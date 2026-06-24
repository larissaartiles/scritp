#!/usr/bin/env bash
#
###################################################################################################
### Script name: align_star_build.slurm
### Carol padilha - 09/07/2024 - last edited 18/07/2024
### Purpose: build genome index before running STAR aligner (just like bowtie_build and bowtie2_PE)
### USAGE: sbatch align_star-build.slurm REF_GENOME.fa [moreoptions] [option_OUT_directory]
### Out files: REF_GENOME_STARindex/SA and others
###################################################################################################

#SBATCH --job-name=star-build
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=56
#SBATCH -o starbuild-%j.out

###--------------------------------------------------------------------------------------###
### using variables to handle jobs ###
###--------------------------------------------------------------------------------------###

### Name of the compute node
HOST=$(hostname)
echo $HOST; date; echo

### Defining variables
REF_GENOME=$1 #reference genome for index build.
moreoptions=$2 #optional and extra parameter.
OUT=$3 #optional output directory (use path /home/carolpadilha/hpv_circ_cervix/data/REFS to save REF_GENOME index in data diretory for other jobs).

### basename for STAR index
refbasename=${REF_GENOME%.fa*} #define that the variable REF_GENOME beasename have .fa

### number of threads for parallel tasks
Nthreads=$SLURM_CPUS_PER_TASK
options=" --runThreadN ${Nthreads} --genomeSAindexNbases 5 ${moreoptions}"

###--------------------------------------------------------------------------------------###
### Loading useful modules ###
###--------------------------------------------------------------------------------------###

module load star

if ! which STAR; then
    echo "STAR command not found, make sure the module is loaded correctly"
    exit 1
fi

################################################################################################
### checking files and creating working directories
################################################################################################
### firula
separator="###------------------------------------------------------------------###" 
printsep () { echo; echo $separator ; date ; echo $separator; echo ;}

### functions
checkfile() { if [[ -f $1 ]] ; then size=$(ls -Lhs $1 | cut -d" " -f1); echo "$1 ($size) OK!"; else echo "- File $1 not found!"; exit; fi; }

################################################################################################

checkfile ${REF_GENOME}

###--------------------------------------------------------------------------------------###
### create output directory for STAR index ###
### if there is no OUT argument- outputDir, else outputDir is inside OUT diretory ###
###--------------------------------------------------------------------------------------###

if [ -z "$OUT" ]; then
    outputDir="${refbasename}_STARindex"
else
    outputDir="${OUT}/${refbasename}_STARindex"
fi

mkdir -p ${outputDir}

###--------------------------------------------------------------------------------------###
### Execute all analysis- building a reference genome index
###--------------------------------------------------------------------------------------###

command="STAR --runMode genomeGenerate --genomeDir ${outputDir} --genomeFastaFiles ${REF_GENOME} ${options}"
echo "### executing: $command"
time $command
echo "### done: $command"
echo; date; echo

checkfile ${outputDir}/SA

###--------------------------------------------------------------------------------------###
### unloading modules ###
###--------------------------------------------------------------------------------------###

module unload star

###--------------------------------------------------------------------------------------###

echo

exit

