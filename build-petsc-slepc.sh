#!/bin/bash 

if [ -z "$VIRTUAL_ENV" ]; then
	echo "ERROR: No virtual environment active. Use: uv run ..."
	echo "Currently using $(which python3)"
	exit 1
fi

python3 checkdeps.py || exit 1

# build PETSc 
[ ! -d "./petsc" ] && git clone https://gitlab.com/petsc/petsc 
pushd petsc 
git checkout --track origin/release 
export PETSC_DIR=$PWD 
export PETSC_ARCH=arch-linux-c-opt 
python ./configure --with-cc=mpicc --with-fc=0 --with-cxx=mpicxx --with-debugging=0 --with-mpi=1 --with-shared-libraries=1 --with-mpi-f90module-visibility=0 
make all 
# make check 

# this is the key to building petsc4py successfully! otherwise, it will fail 
NUMPY_INCLUDE="$(python -c 'import numpy; print(numpy.get_include())')"
ln -sfv "$NUMPY_INCLUDE/numpy" "$PETSC_DIR/$PETSC_ARCH/include" 

# build & install petsc4py in current virtual environment 
uv pip install src/binding/petsc4py 
popd

# build SLEPc 
[ ! -d "./slepc" ] && git clone https://gitlab.com/slepc/slepc 
pushd slepc 
git checkout --track origin/release 
export SLEPC_DIR=$PWD 
python ./configure 
make all 
# make check 

# build & install slepc4py 
uv pip install src/binding/slepc4py 
popd
